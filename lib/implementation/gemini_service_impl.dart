import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:docuflow_ai/model/documentation_model.dart';
import 'package:docuflow_ai/model/serializers.dart';
import 'package:docuflow_ai/service/gemini_service.dart';
import 'package:flutter/foundation.dart';

// --- Custom Exceptions ---

class GeminiApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic errorData;

  GeminiApiException(this.message, [this.statusCode, this.errorData]);

  @override
  String toString() {
    return 'GeminiApiException: $message (Status Code: ${statusCode ?? 'N/A'})'
        '${errorData != null ? '\nError Data: $errorData' : ''}';
  }
}

/// Implementation of the [GeminiService] using the Gemini REST API with Dio.
class GeminiServiceImpl implements GeminiService {
  final Dio _dio;

  GeminiServiceImpl(this._dio);

  @override
  Future<DocumentationModel> generateDocumentation({
    required Uint8List videoBytes,
    required String mimeType,
    required String fileName,
  }) async {
    debugPrint('--- Starting Documentation Generation ---');
    try {
      debugPrint('1. Starting resumable upload for $fileName');
      final fileDetails = await _resumableUpload(
        videoBytes: videoBytes,
        mimeType: mimeType,
        fileName: fileName,
      );
      final String uploadedFileName = fileDetails['name'];
      final String fileUri = fileDetails['uri'];
      final String uploadedMimeType = fileDetails['mimeType'];
      debugPrint('   - Upload successful: $uploadedFileName');

      debugPrint('2. Polling file status...');
      await _pollFileStatus(uploadedFileName);
      debugPrint('   - File is now ACTIVE');

      debugPrint('3. Generating content from model...');
      final rawJsonResponse = await _generateContent(fileUri, uploadedMimeType);
      debugPrint('   - Raw response received from model');

      debugPrint('4. Parsing Gemini response...');
      final documentation = await _parseGeminiResponse(rawJsonResponse);
      debugPrint('   - Response parsed successfully');
      debugPrint('--- Documentation Generation Complete ---');
      return documentation;
    } on DioException catch (e) {
      debugPrint('--- DIO ERROR ---');
      debugPrint('A network error occurred during documentation generation.');
      debugPrint('Error: ${e.message}');
      debugPrint('Response: ${e.response?.data}');
      throw GeminiApiException('A network error occurred: ${e.message}', e.response?.statusCode, e.response?.data);
    } on TimeoutException {
      debugPrint('--- TIMEOUT ERROR ---');
      debugPrint('The file processing or upload timed out.');
      throw GeminiApiException('The file processing or upload timed out.');
    } on GeminiApiException catch(e) {
      debugPrint('--- GEMINI API ERROR ---');
      debugPrint(e.toString());
      rethrow;
    } catch (e, s) {
      debugPrint('--- UNEXPECTED ERROR ---');
      debugPrint('An unexpected error occurred during documentation generation.');
      debugPrint('Error: $e');
      debugPrint('Stack Trace: $s');
      throw GeminiApiException('An unexpected error occurred: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> _resumableUpload({
    required Uint8List videoBytes,
    required String mimeType,
    required String fileName,
  }) async {
    final int videoSize = videoBytes.length;

    if (!mimeType.startsWith('video/')) {
      throw GeminiApiException('Invalid file type. Please upload a video.');
    }

    const String startUploadUrl = 'https://generativelanguage.googleapis.com/upload/v1beta/files';
    final startSessionResponse = await _dio.post(
      startUploadUrl,
      options: Options(headers: {
        'X-Goog-Upload-Protocol': 'resumable',
        'X-Goog-Upload-Command': 'start',
        'X-Goog-Upload-Header-Content-Length': videoSize.toString(),
        'X-Goog-Upload-Header-Content-Type': mimeType,
        'Content-Type': 'application/json',
      }),
      data: {'file': {'displayName': fileName}},
    );

    final uploadUrl = startSessionResponse.headers.value('x-goog-upload-url');
    if (uploadUrl == null) {
      throw GeminiApiException("Failed to get 'x-goog-upload-url'.", startSessionResponse.statusCode, startSessionResponse.data);
    }

    final uploadResponse = await _dio.post(
      uploadUrl,
      data: videoBytes,
      options: Options(headers: {
        'X-Goog-Upload-Command': 'upload, finalize',
        'X-Goog-Upload-Offset': '0',
        'Content-Type': mimeType,
        'Content-Length': videoSize.toString(),
      }),
    );

    if (uploadResponse.statusCode != 200 || uploadResponse.data['file'] == null) {
      throw GeminiApiException('Failed to finalize file upload.', uploadResponse.statusCode, uploadResponse.data);
    }
    return uploadResponse.data['file'];
  }

  Future<void> _pollFileStatus(String fileName) async {
    const int maxRetries = 24;
    const Duration retryDelay = Duration(seconds: 5);

    for (int i = 0; i < maxRetries; i++) {
      await Future.delayed(retryDelay);
      debugPrint('   - Polling attempt ${i + 1}/$maxRetries...');
      final response = await _dio.get('https://generativelanguage.googleapis.com/v1beta/$fileName');
      if (response.statusCode != 200 || response.data == null) {
        throw GeminiApiException('Failed to get file status.', response.statusCode, response.data);
      }
      final String status = response.data['state'];
      debugPrint('   - File status: $status');
      if (status == 'ACTIVE') return;
      if (status == 'FAILED') throw GeminiApiException('File processing failed.', null, response.data);
    }
    throw TimeoutException('File processing timed out.');
  }

  Future<String> _generateContent(String fileUri, String mimeType) async {
    const String prompt = """
You are an expert technical writer tasked with creating software documentation from a screen recording. Analyze the following video and generate a complete documentation in JSON format.

The JSON output should follow this exact structure:
{
  "applicationName": "Name of the Application",
  "summary": "A brief summary of the application's purpose and main functionality shown in the video.",
  "workflow": [
    {
      "step": 1,
      "description": "Detailed description of the first user action."
    },
    {
      "step": 2,
      "description": "Detailed description of the second user action."
    }
  ],
  "features": [
    {
      "featureName": "Feature A",
      "description": "Description of what Feature A does."
    }
  ],
  "screens": [
    {
      "screenName": "Login Screen",
      "description": "Description of the Login Screen and its elements.",
      "elements": [
        {"element": "Username Field", "description": "Accepts user's email."},
        {"element": "Password Field", "description": "Accepts user's password."}
      ]
    }
  ],
  "userGuidance": [
    {
      "step": 1,
      "title": "How to Log In",
      "instruction": "Enter your credentials and tap the login button.",
      "expectedResult": "You will be redirected to the dashboard."
    }
  ]
}

Analyze the video carefully and provide a comprehensive and accurate JSON output. Do not include any explanatory text or markdown formatting outside of the JSON structure.
""";

    final modelsResponse = await _dio.get('https://generativelanguage.googleapis.com/v1beta/models');
    if (modelsResponse.statusCode != 200 || modelsResponse.data?['models'] == null) {
      throw GeminiApiException('Failed to list available models.', modelsResponse.statusCode, modelsResponse.data);
    }
    final models = modelsResponse.data['models'] as List;
    final supportedModel = models.firstWhere(
      (model) => (model['name'] as String).contains('gemini-1.5-flash') && List<String>.from(model['supportedGenerationMethods']).contains('generateContent'),
      orElse: () => models.firstWhere((model) => List<String>.from(model['supportedGenerationMethods']).contains('generateContent'), orElse: () => null),
    );

    if (supportedModel == null) {
      throw GeminiApiException('No model supporting "generateContent" could be found.');
    }
    final String modelName = supportedModel['name'];
    debugPrint('   - Using model: $modelName');

    final requestBody = {
      'contents': [{'parts': [{'text': prompt}, {'file_data': {'mime_type': mimeType, 'file_uri': fileUri}}]}],
      'generationConfig': {'response_mime_type': 'application/json'}
    };

    final response = await _dio.post(
      'https://generativelanguage.googleapis.com/v1beta/$modelName:generateContent',
      data: requestBody,
    );

    if (response.data == null || response.data['candidates'] == null || response.data['candidates'].isEmpty) {
      throw GeminiApiException('Invalid response from model.', response.statusCode, response.data);
    }
    final String? textResponse = response.data['candidates']?[0]['content']['parts']?[0]['text'];
    if (textResponse == null || textResponse.isEmpty) {
      throw GeminiApiException('Received an empty text response from the model.', response.statusCode, response.data);
    }
    return textResponse;
  }

  /// Safely parses the Gemini API response, handling various JSON formats and markdown wrapping.
  Future<DocumentationModel> _parseGeminiResponse(String rawResponse) async {
    debugPrint('===== RAW GEMINI RESPONSE =====');
    debugPrint(rawResponse);
    debugPrint('');

    try {
      final cleanedJson = _extractJsonFromResponse(rawResponse);
      debugPrint('===== CLEANED JSON =====');
      debugPrint(cleanedJson);
      debugPrint('');

      final decodedData = jsonDecode(cleanedJson);
      debugPrint('===== PARSED TYPE =====');
      debugPrint('Type: ${decodedData.runtimeType}');
      debugPrint('');

      final documentationMap = _normalizeToDocumentationMap(decodedData);
      final documentation = serializers.deserializeWith(DocumentationModel.serializer, documentationMap);

      if (documentation == null) {
        throw GeminiApiException('Failed to deserialize the JSON response.');
      }

      return documentation;
    } on FormatException catch (e) {
      debugPrint('--- JSON PARSING FAILED ---');
      debugPrint('FormatException: $e');
      throw GeminiApiException('Failed to parse JSON from Gemini response: ${e.message}');
    } on GeminiApiException {
      rethrow;
    } catch (e) {
      debugPrint('--- JSON PARSING FAILED ---');
      debugPrint('Unexpected error during parsing: $e');
      throw GeminiApiException('Failed to parse Gemini response: ${e.toString()}');
    }
  }

  /// Extracts valid JSON from the Gemini response string.
  String _extractJsonFromResponse(String raw) {
    if (raw.isEmpty) {
      throw const FormatException('Received empty response from Gemini');
    }

    // Remove markdown code fences
    String cleaned = raw.replaceAll(RegExp(r'^```json\s*'), '').replaceAll(RegExp(r'^```\s*'), '').replaceAll(RegExp(r'\s*```$'), '');

    // Find the first '[' or '{'
    final openBraceIndex = cleaned.indexOf('{');
    final openBracketIndex = cleaned.indexOf('[');

    int startIndex = -1;
    if (openBraceIndex != -1 && openBracketIndex != -1) {
      startIndex = openBraceIndex < openBracketIndex ? openBraceIndex : openBracketIndex;
    } else if (openBraceIndex != -1) {
      startIndex = openBraceIndex;
    } else if (openBracketIndex != -1) {
      startIndex = openBracketIndex;
    } else {
      throw const FormatException('No JSON object or array found in response');
    }

    // Find the last '}' or ']'
    final closeBraceIndex = cleaned.lastIndexOf('}');
    final closeBracketIndex = cleaned.lastIndexOf(']');

    int endIndex = -1;
    if (closeBraceIndex != -1 && closeBracketIndex != -1) {
      endIndex = closeBraceIndex > closeBracketIndex ? closeBraceIndex : closeBracketIndex;
    } else if (closeBraceIndex != -1) {
      endIndex = closeBraceIndex;
    } else if (closeBracketIndex != -1) {
      endIndex = closeBracketIndex;
    } else {
      throw const FormatException('No closing bracket found in response');
    }

    if (startIndex >= endIndex) {
      throw const FormatException('Invalid JSON structure: start index exceeds end index');
    }

    return cleaned.substring(startIndex, endIndex + 1).trim();
  }

  /// Normalizes the decoded JSON to a DocumentationModel-compatible map.
  Map<String, dynamic> _normalizeToDocumentationMap(dynamic decodedData) {
    if (decodedData is List) {
      debugPrint('Detected List response - treating as timeline/event array');
      return _convertTimelineToDocumentation(decodedData);
    } else if (decodedData is Map<String, dynamic>) {
      debugPrint('Detected Map response - checking if complete documentation or timeline');
      // Check if it looks like a complete DocumentationModel
      if (_isCompleteDocumentationModel(decodedData)) {
        debugPrint('Detected complete DocumentationModel - using as-is');
        return decodedData;
      } else if (decodedData.containsKey('timeline') && decodedData['timeline'] is List) {
        debugPrint('Detected wrapped timeline in Map - extracting');
        return _convertTimelineToDocumentation(decodedData['timeline']);
      } else {
        debugPrint('Treating Map as documentation structure');
        return decodedData;
      }
    } else {
      throw GeminiApiException('Expected JSON object or array, got: ${decodedData.runtimeType}');
    }
  }

  bool _isCompleteDocumentationModel(Map<String, dynamic> data) {
    final hasAppName = data.containsKey('applicationName') && data['applicationName'] is String;
    final hasScreens = data.containsKey('screens') && data['screens'] is List;
    final hasWorkflow = data.containsKey('workflow') && data['workflow'] is List;
    final hasFeatures = data.containsKey('features') && data['features'] is List;
    final hasUserGuidance = data.containsKey('userGuidance') && data['userGuidance'] is List;
    
    return hasAppName && (hasScreens || hasWorkflow || hasFeatures || hasUserGuidance);
  }

  Map<String, dynamic> _convertTimelineToDocumentation(List timeline) {
    debugPrint('Converting timeline with ${timeline.length} events to DocumentationModel');
    
    if (timeline.isEmpty) {
      debugPrint('Timeline is empty, returning default structure');
      return {
        'applicationName': 'Application',
        'workflow': [],
        'screens': [],
        'features': [],
        'userGuidance': [],
      };
    }

    List<Map<String, dynamic>> events = [];
    for (int i = 0; i < timeline.length; i++) {
      final item = timeline[i];
      if (item is Map<String, dynamic>) {
        events.add(item);
      } else {
        debugPrint('Warning: Timeline item $i is not a Map, skipping');
      }
    }

    final appName = _detectApplicationName(events);
    debugPrint('Detected application name: $appName');

    final workflow = _convertEventsToWorkflow(events);
    debugPrint('Converted ${events.length} events to ${workflow.length} workflow steps');

    final screens = _extractScreensFromEvents(events);
    debugPrint('Extracted ${screens.length} screens from events');

    final userGuidance = _generateUserGuidanceFromWorkflow(workflow);
    debugPrint('Generated ${userGuidance.length} guidance steps');

    return {
      'applicationName': appName,
      'workflow': workflow,
      'screens': screens,
      'features': [],
      'userGuidance': userGuidance,
    };
  }

  String _detectApplicationName(List<Map<String, dynamic>> events) {
    if (events.isEmpty) return 'Application';

    for (final event in events) {
      final description = event['event']?.toString().toLowerCase() ?? '';
      
      if (description.contains('whatsapp')) return 'WhatsApp';
      if (description.contains('instagram')) return 'Instagram';
      if (description.contains('facebook')) return 'Facebook';
      if (description.contains('twitter')) return 'Twitter';
      if (description.contains('gmail')) return 'Gmail';
      if (description.contains('youtube')) return 'YouTube';
      
      final match = RegExp(r'on the\s+([A-Za-z\s]+?)(?:\s+screen|\s+app|$)', caseSensitive: false).firstMatch(description);
      if (match != null && match.group(1) != null) {
        final detected = match.group(1)!.trim();
        if (detected.isNotEmpty && detected.length < 50) {
          return detected;
        }
      }
    }

    return 'Application Documentation';
  }

  List<Map<String, dynamic>> _convertEventsToWorkflow(List<Map<String, dynamic>> events) {
    return events.asMap().entries.map((entry) {
      final index = entry.key;
      final event = entry.value;
      
      final time = event['time']?.toString() ?? 'Unknown';
      final description = event['event']?.toString() ?? 'Unknown event';
      
      return {
        'step': index + 1,
        'description': '[$time] $description',
      };
    }).toList();
  }

  List<Map<String, dynamic>> _extractScreensFromEvents(List<Map<String, dynamic>> events) {
    final screenMap = <String, Map<String, dynamic>>{};
    
    for (final event in events) {
      final description = event['event']?.toString() ?? '';
      
      if (description.toLowerCase().contains('screen')) {
        final screenName = _extractScreenName(description);
        
        if (!screenMap.containsKey(screenName)) {
          screenMap[screenName] = {
            'screenName': screenName,
          };
        }
      }
    }
    
    return screenMap.values.toList();
  }

  String _extractScreenName(String description) {
    final match = RegExp(r'on\s+(?:the\s+)?([A-Za-z\s]+?)(?:\s+screen|\s+page|$)', caseSensitive: false).firstMatch(description);
    if (match != null && match.group(1) != null) {
      final extracted = match.group(1)!.trim();
      if (extracted.isNotEmpty && extracted.length < 100) {
        return extracted;
      }
    }

    final screenMatch = RegExp(r'(\w+(?:\s+\w+)?)\s+screen', caseSensitive: false).firstMatch(description);
    if (screenMatch != null && screenMatch.group(1) != null) {
      return screenMatch.group(1)!.trim();
    }

    return 'Screen';
  }

  List<Map<String, dynamic>> _generateUserGuidanceFromWorkflow(List<Map<String, dynamic>> workflow) {
    if (workflow.isEmpty) return [];

    final guidance = <Map<String, dynamic>>[];
    
    for (int i = 0; i < workflow.length; i++) {
      final step = workflow[i];
      final description = step['description']?.toString() ?? '';
      
      final timeMatch = RegExp(r'\[([^\]]+)\]').firstMatch(description);
      final time = timeMatch != null ? timeMatch.group(1) : 'Step ${i + 1}';
      
      final cleanDescription = description.replaceAll(RegExp(r'^\[[^\]]+\]\s*'), '').trim();
      
      guidance.add({
        'step': i + 1,
        'title': 'Step ${i + 1}: $time',
        'instruction': cleanDescription,
        'expectedResult': i < workflow.length - 1 
            ? 'Proceed to the next step'
            : 'Task completed',
      });
    }

    return guidance;
  }
}