import 'dart:io';

import 'package:docuflow_ai/model/documentation_model.dart';

/// An abstract service for interacting with the Gemini API.
///
/// This service defines the contract for generating documentation from a video file.
abstract class GeminiService {
  /// Generates documentation from the provided [video] file.
  ///
  /// Returns a [Future] that completes with a [DocumentationModel].
  Future<DocumentationModel> generateDocumentation(File video);
}
