import 'dart:io';

import 'package:docuflow_ai/model/documentation_model.dart';
import 'package:docuflow_ai/service/gemini_service.dart';

/// A repository for managing documentation generation.
///
/// This repository provides a high-level interface for generating documentation
/// from a video file, abstracting the underlying data source.
class DocumentationRepository {
  /// The Gemini service used to generate documentation.
  final GeminiService _geminiService;

  /// Creates a new instance of [DocumentationRepository].
  ///
  /// The [geminiService] is required to communicate with the documentation
  /// generation service.
  DocumentationRepository(this._geminiService);

  /// Generates documentation from the provided [video] file.
  ///
  /// Returns a [Future] that completes with a [DocumentationModel].
  /// Throws an exception if the documentation generation fails.
  Future<DocumentationModel> generateDocumentation(File video) async {
    try {
      return await _geminiService.generateDocumentation(video);
    } on Exception catch (e) {
      // Rethrow the exception with a more specific message.
      throw Exception('Failed to generate documentation: $e');
    }
  }
}
