import 'dart:typed_data';
import 'package:docuflow_ai/model/documentation_model.dart';
import 'package:docuflow_ai/service/gemini_service.dart';

/// A repository for managing documentation generation.
class DocumentationRepository {
  final GeminiService _geminiService;

  DocumentationRepository(this._geminiService);

  /// Generates documentation from the provided video bytes.
  Future<DocumentationModel> generateDocumentation({
    required Uint8List videoBytes,
    required String mimeType,
    required String fileName,
  }) async {
    try {
      return await _geminiService.generateDocumentation(
        videoBytes: videoBytes,
        mimeType: mimeType,
        fileName: fileName,
      );
    } on Exception catch (e) {
      throw Exception('Failed to generate documentation: $e');
    }
  }
}