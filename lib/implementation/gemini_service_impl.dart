import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:docuflow_ai/model/documentation_model.dart';
import 'package:docuflow_ai/model/serializers.dart';
import 'package:docuflow_ai/service/gemini_service.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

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
///
/// This class implements the full resumable upload protocol as required by the
/// Gemini File API for large files like videos.
class GeminiServiceImpl implements GeminiService {
  final Dio _dio;

  /// Creates a new instance of [GeminiServiceImpl].
  ///
  /// The [dio] client should be pre-configured with the base URL and API key.
  GeminiServiceImpl(this._dio);

  /// The main method to generate documentation from a video file.
  @override
  Future<DocumentationModel> generateDocumentation(File video) async {
    try {
      // Steps 1-6: Perform the full resumable upload flow.
      final fileDetails = await _resumableUpload(video);
      final String fileName = fileDetails['name']; // e.g., "files/12345"
      final String fileUri = fileDetails['uri'];
      final String mimeType = fileDetails['mimeType'];

      // Step 7: Wait for the file to be processed and become active.
      await _pollFileStatus(fileName);

      // Step 8: Send the prompt with the file URI to the generative model.
      final String jsonResponse = await _generateContent(fileUri, mimeType);

      // Step 9 & 10: Clean and parse the JSON response into the data model.
      final cleanedJson = _cleanJson(jsonResponse);
      final jsonData = jsonDecode(cleanedJson);
      final documentation = serializers.deserializeWith(DocumentationModel.serializer, jsonData);

      if (documentation == null) {
        throw GeminiApiException('Failed to deserialize the JSON response into a DocumentationModel.');
      }

      print('Successfully generated documentation!');
      return documentation;
    } on DioException catch (e) {
      print('DioException caught: ${e.message}');
      print('DioException response data: ${e.response?.data}');
      throw GeminiApiException(
        'A network error occurred: ${e.message}',
        e.response?.statusCode,
        e.response?.data,
      );
    } on TimeoutException {
      throw GeminiApiException('The file processing or upload timed out.');
    } on GeminiApiException {
      rethrow; // Rethrow custom exceptions directly.
    } catch (e, s) {
      print('An unexpected error occurred: $e\n$s');
      throw GeminiApiException('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Implements the full resumable upload protocol for the Gemini API.
  Future<Map<String, dynamic>> _resumableUpload(File video) async {
    final String videoFileName = p.basename(video.path);
    final String? mimeType = lookupMimeType(video.path);
    final int videoSize = await video.length();

    if (mimeType == null || !mimeType.startsWith('video/')) {
      throw GeminiApiException('Invalid file type. Please upload a video.');
    }

    // --- STEP 1: Start the resumable upload session ---
    const String startUploadUrl = 'https://generativelanguage.googleapis.com/upload/v1beta/files';
    print('STEP 1: Starting resumable upload session at: $startUploadUrl');

    final startSessionResponse = await _dio.post(
      startUploadUrl,
      options: Options(
        headers: {
          'X-Goog-Upload-Protocol': 'resumable',
          'X-Goog-Upload-Command': 'start',
          'X-Goog-Upload-Header-Content-Length': videoSize.toString(),
          'X-Goog-Upload-Header-Content-Type': mimeType,
          'Content-Type': 'application/json',
        },
      ),
      data: {
        'file': {'displayName': videoFileName}
      },
    );

    print('Start session status: ${startSessionResponse.statusCode}');
    print('Start session headers: ${startSessionResponse.headers}');

    // --- STEP 2: Extract the upload URL from the response headers ---
    final uploadUrl = startSessionResponse.headers.value('x-goog-upload-url');
    if (uploadUrl == null) {
      throw GeminiApiException(
        "Failed to get 'x-goog-upload-url' from session start response header.",
        startSessionResponse.statusCode,
        startSessionResponse.data,
      );
    }
    print('STEP 2: Extracted upload URL: $uploadUrl');

    // --- STEP 3: Upload the raw file bytes ---
    print('STEP 3: Uploading file bytes...');
    final videoBytes = await video.readAsBytes();

    // Use a separate Dio instance for the upload to avoid sending the API key
    // to the Google Storage URL.
    final uploadDio = Dio();
    final uploadResponse = await uploadDio.post(
      uploadUrl,
      data: videoBytes,
      options: Options(
        headers: {
          'X-Goog-Upload-Offset': '0',
          'X-Goog-Upload-Command': 'upload, finalize',
          'Content-Type': mimeType,
        },
      ),
      onSendProgress: (sent, total) {
        final percentage = total > 0 ? (sent / total * 100).toStringAsFixed(1) : 0;
        print('Upload progress: $percentage% ($sent/$total bytes)');
      },
    );

    print('Upload response status: ${uploadResponse.statusCode}');
    print('Upload response data: ${uploadResponse.data}');

    // --- STEP 4 & 6: Extract file metadata from the final upload response ---
    if (uploadResponse.statusCode != 200 || uploadResponse.data['file'] == null) {
      throw GeminiApiException(
        'Failed to finalize file upload.',
        uploadResponse.statusCode,
        uploadResponse.data,
      );
    }

    print('STEP 4 & 6: File upload successful. Final file metadata received.');
    return uploadResponse.data['file'];
  }

  /// STEP 7: Polls the file processing status until it's 'ACTIVE'.
  Future<void> _pollFileStatus(String fileName) async {
    print('STEP 7: Polling file status for: $fileName');
    const int maxRetries = 24; // 2 minutes with 5-second intervals
    const Duration retryDelay = Duration(seconds: 5);

    for (int i = 0; i < maxRetries; i++) {
      await Future.delayed(retryDelay);
      print('Polling attempt #${i + 1}');

      final response = await _dio.get('https://generativelanguage.googleapis.com/v1beta/$fileName');

      print('Polling response status: ${response.statusCode}');
      print('Polling response data: ${response.data}');

      if (response.statusCode != 200 || response.data == null) {
        throw GeminiApiException('Failed to get file status.', response.statusCode, response.data);
      }

      final String status = response.data['state'];
      print('Current file state: $status');

      if (status == 'ACTIVE') {
        print('File is now ACTIVE.');
        return; // File is ready.
      } else if (status == 'FAILED') {
        throw GeminiApiException('File processing failed on the server.', null, response.data);
      }
      // If still 'PROCESSING', wait and retry.
    }

    throw TimeoutException('File processing did not complete within the expected time.');
  }

  /// STEP 8: Dynamically finds a supported model and sends the prompt.
  Future<String> _generateContent(String fileUri, String mimeType) async {
    print('STEP 8: Finding a suitable model and generating content for file: $fileUri');

    // --- 8a: List available models ---
    print('Listing available models from v1beta...');
    final modelsResponse = await _dio.get('https://generativelanguage.googleapis.com/v1beta/models');
    if (modelsResponse.statusCode != 200 || modelsResponse.data?['models'] == null) {
      throw GeminiApiException('Failed to list available models.', modelsResponse.statusCode, modelsResponse.data);
    }

    final models = modelsResponse.data['models'] as List;
    print('Available models for your API key:');
    models.forEach((model) {
      print('- ${model['name']} (Supports: ${model['supportedGenerationMethods']})');
    });

    // --- 8b: Find a suitable model ---
    // Prefer '1.5-flash' or '1.5-pro' models that can generate content.
    dynamic supportedModel = models.firstWhere(
      (model) {
        final name = model['name'] as String;
        final supportedMethods = List<String>.from(model['supportedGenerationMethods']);
        // Check for modern models that are good for video
        return (name.contains('gemini-1.5-flash') || name.contains('gemini-1.5-pro')) &&
               supportedMethods.contains('generateContent');
      },
      orElse: () => null,
    );

    if (supportedModel == null) {
      // Fallback to any other model that supports 'generateContent' if modern ones aren't found.
      print("Could not find a 'gemini-1.5-flash' or 'gemini-1.5-pro' model. Looking for any available model...");
      supportedModel = models.firstWhere(
        (model) => List<String>.from(model['supportedGenerationMethods']).contains('generateContent'),
        orElse: () => null,
      );
    }

    if (supportedModel == null) {
      throw GeminiApiException('No model supporting "generateContent" could be found for your API key.');
    }

    // The model name from the API is the full resource name, e.g., "models/gemini-1.5-flash-latest".
    final String modelName = supportedModel['name'];
    print('Selected model: $modelName');

    // --- 8c: Generate content with the selected model ---
    const String prompt = """
You are an expert software documentation generator.
Analyze the uploaded application demo video.

Your task is to identify the application's name, screens, user workflow, key features, and user guidance, and then return this information in a specific JSON format.

**IMPORTANT**: The JSON response MUST strictly follow this structure. Do not add extra fields or deviate from the specified format.

- `applicationName`: (string) The name of the application.
- `screens`: (array of objects) A list of all identified screens. Each object must have a `screenName` key.
- `workflow`: (array of objects) A list of steps in the user workflow. Each object must have `step` and `description` keys.
- `features`: (array of objects) A list of key features. Each object must have `featureName` and `description` keys.
- `userGuidance`: (array of objects) A list of steps for user guidance. Each object must have `step`, `title`, `instruction`, and `expectedResult` keys.

Example of the required JSON structure:
```json
{
  "applicationName": "Example App",
  "screens": [
    {
      "screenName": "Login Screen"
    },
    {
      "screenName": "Dashboard"
    }
  ],
  "workflow": [
    {
      "step": 1,
      "description": "User opens the app and is presented with the Login Screen."
    },
    {
      "step": 2,
      "description": "User enters credentials and taps the login button."
    }
  ],
  "features": [
    {
      "featureName": "User Authentication",
      "description": "Allows users to securely log in to the application."
    },
    {
      "featureName": "Dashboard Overview",
      "description": "Provides a summary of key information after login."
    }
  ],
  "userGuidance": [
    {
      "step": 1,
      "title": "Open Application",
      "instruction": "Launch the application from your device.",
      "expectedResult": "The Home screen is displayed."
    }
  ]
}
```

Return ONLY the valid JSON object. Do not include any other text or markdown formatting outside of the JSON itself.
""";

    final requestBody = {
      'contents': [
        {
          'parts': [
            {'text': prompt},
            {
              'file_data': {
                'mime_type': mimeType,
                'file_uri': fileUri,
              }
            }
          ]
        }
      ],
      'generationConfig': {
        'response_mime_type': 'application/json',
      }
    };

    // The URL format is: v1beta/models/gemini-1.5-flash-latest:generateContent
    // The modelName variable already contains the "models/..." part.
    final response = await _dio.post(
      'https://generativelanguage.googleapis.com/v1beta/$modelName:generateContent',
      data: requestBody,
    );

    print('generateContent response status: ${response.statusCode}');
    print('generateContent response data: ${response.data}');

    if (response.data == null ||
        response.data['candidates'] == null ||
        response.data['candidates'].isEmpty) {
      throw GeminiApiException(
          'Invalid response from model: "candidates" field is missing or empty.',
          response.statusCode,
          response.data);
    }

    final String? textResponse = response.data['candidates']?[0]['content']['parts']?[0]['text'];

    if (textResponse == null || textResponse.isEmpty) {
      throw GeminiApiException('Received an empty text response from the model.', response.statusCode, response.data);
    }

    print('STEP 9: Received raw text response from model.');
    return textResponse;
  }

  /// STEP 10: Cleans and deserializes the JSON string.
  String _cleanJson(String rawJson) {
    print('STEP 10: Cleaning and deserializing JSON response.');
    // Handles markdown code blocks like ```json ... ```
    final trimmedJson = rawJson.trim().replaceFirst('```json', '').replaceFirst('```', '').trim();

    final startIndex = trimmedJson.indexOf('{');
    final endIndex = trimmedJson.lastIndexOf('}');

    if (startIndex == -1 || endIndex == -1 || endIndex < startIndex) {
      throw GeminiApiException('Invalid JSON format: No valid JSON object found in the response.', null, rawJson);
    }

    return trimmedJson.substring(startIndex, endIndex + 1);
  }
}