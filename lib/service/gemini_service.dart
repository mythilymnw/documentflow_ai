import 'dart:typed_data';
import 'package:docuflow_ai/model/documentation_model.dart';

/// An abstract service for interacting with the Gemini API.
/// This service defines the contract for generating documentation from video data.
abstract class GeminiService {
  /// Generates documentation from the provided video [bytes].
  ///
  /// Requires [videoBytes], the [mimeType] of the video, and a [fileName].
  /// Returns a [Future] that completes with a [DocumentationModel].
  Future<DocumentationModel> generateDocumentation({
    required Uint8List videoBytes,
    required String mimeType,
    required String fileName,
  });
}