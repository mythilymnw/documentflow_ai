import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:docuflow_ai/implementation/gemini_service_impl.dart';
import 'package:docuflow_ai/model/documentation_model.dart';
import 'package:docuflow_ai/repository/documentation_repository.dart';
import 'package:docuflow_ai/service/gemini_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents the state of the documentation generation process.
class DocumentationState {
  /// The video file selected by the user.
  final PlatformFile? selectedVideo;

  /// Whether the documentation is currently being generated.
  final bool isLoading;

  /// The generated documentation model.
  final DocumentationModel? documentation;

  /// An error message, if any error occurred.
  final String? errorMessage;

  /// Creates a new instance of [DocumentationState].
  DocumentationState({
    this.selectedVideo,
    this.isLoading = false,
    this.documentation,
    this.errorMessage,
  });

  /// Creates a copy of the current state with the given fields replaced.
  DocumentationState copyWith({
    PlatformFile? selectedVideo,
    bool? isLoading,
    DocumentationModel? documentation,
    String? errorMessage,
    bool clearVideo = false,
    bool clearError = false,
    bool clearDocumentation = false,
  }) {
    return DocumentationState(
      selectedVideo: clearVideo ? null : selectedVideo ?? this.selectedVideo,
      isLoading: isLoading ?? this.isLoading,
      documentation:
          clearDocumentation ? null : documentation ?? this.documentation,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

/// The ViewModel for the documentation screen, responsible for managing state
/// and business logic.
class DocumentationViewModel extends Notifier<DocumentationState> {
  @override
  DocumentationState build() {
    // Returns the initial state.
    return DocumentationState();
  }

  /// Allows the user to select a video file from their device.
  Future<void> selectVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result != null && result.files.isNotEmpty) {
      state = state.copyWith(
        selectedVideo: result.files.single,
        clearError: true,
        clearDocumentation: true,
      );
    }
  }

  /// Removes the currently selected video.
  void removeVideo() {
    state = state.copyWith(clearVideo: true);
  }

  /// Generates documentation from the selected video file.
  Future<void> generateDocumentation() async {
    if (state.selectedVideo == null || state.selectedVideo!.path == null) {
      state = state.copyWith(errorMessage: 'Please select a video file first.');
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final videoFile = File(state.selectedVideo!.path!);

      // Read video file bytes
      final videoBytes = await videoFile.readAsBytes();

      // Detect MIME type from file extension
      final fileExtension = videoFile.path.split('.').last.toLowerCase();
      final mimeType = _getMimeType(fileExtension);

      // Get file name from path
      final fileName = videoFile.path.split('/').last;

      // Generate documentation through repository
      final repository = ref.read(documentationRepositoryProvider);
      final newDocumentation = await repository.generateDocumentation(
        videoBytes: videoBytes,
        mimeType: mimeType,
        fileName: fileName,
      );

      state = state.copyWith(
        isLoading: false,
        documentation: newDocumentation,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to generate documentation: ${e.toString()}',
      );
    }
  }

  /// Determines the MIME type based on file extension.
  String _getMimeType(String extension) {
    switch (extension) {
      case 'mp4':
        return 'video/mp4';
      case 'avi':
        return 'video/x-msvideo';
      case 'mov':
        return 'video/quicktime';
      case 'flv':
        return 'video/x-flv';
      case 'wmv':
        return 'video/x-ms-wmv';
      case 'mkv':
        return 'video/x-matroska';
      case 'webm':
        return 'video/webm';
      case 'ogv':
        return 'video/ogg';
      default:
        return 'video/mp4'; // Default fallback
    }
  }
}

// --- Providers ---

/// Provider for the [DocumentationViewModel].
final documentationViewModelProvider =
    NotifierProvider<DocumentationViewModel, DocumentationState>(
  DocumentationViewModel.new,
);

/// Provider for the [DocumentationRepository].
///
/// This abstracts the data source from the ViewModel.
final documentationRepositoryProvider = Provider<DocumentationRepository>((ref) {
  final geminiService = ref.watch(geminiServiceProvider);
  return DocumentationRepository(geminiService);
});

/// Provider for the [GeminiService].
///
/// This abstracts the implementation of the Gemini API calls.
final geminiServiceProvider = Provider<GeminiService>((ref) {
  final dio = ref.watch(dioProvider);
  return GeminiServiceImpl(dio);
});

/// Provider for the [Dio] client.
///
/// It is configured with the base URL and API key for the Gemini API.
final dioProvider = Provider<Dio>((ref) {
  // const apiKey = String.fromEnvironment('GEMINI_API_KEY');

  if (apiKey.isEmpty) {
    throw AssertionError(
        'GEMINI_API_KEY is not set. Please provide it via --dart-define=GEMINI_API_KEY=YOUR_KEY');
  }

  final options = BaseOptions(
    baseUrl: 'https://generativelanguage.googleapis.com',
    headers: {
      'Content-Type': 'application/json',
      'x-goog-api-key': apiKey,
    },
    connectTimeout: const Duration(seconds: 60),
    receiveTimeout: const Duration(seconds: 60),
  );

  return Dio(options);
});