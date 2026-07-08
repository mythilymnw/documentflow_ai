import 'package:docuflow_ai/viewmodel/documentation_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets/custom_header.dart';
import '../widgets/upload_video_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(documentationViewModelProvider);
    final viewModel = ref.read(documentationViewModelProvider.notifier);

    ref.listen(documentationViewModelProvider, (previous, next) {
      // Show an error message if something goes wrong.
      if (next.errorMessage != null && next.errorMessage!.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!)),
        );
      }
      // Navigate to the documentation page on successful generation.
      if (previous?.isLoading == true && !next.isLoading && next.documentation != null) {
        context.go('/documentation', extra: next.documentation);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('DocuGen AI', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CustomHeader(
                  title: 'Generate Documentation',
                  description:
                      'Upload your application demo video. Our Generative AI will analyze the features and write structured documentation.',
                ),
                const SizedBox(height: 40),
                VideoUploadZone(
                  selectedFile: state.selectedVideo,
                  isLoading: state.isLoading,
                  onTap: viewModel.selectVideo,
                  onRemove: viewModel.removeVideo,
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: state.selectedVideo == null || state.isLoading
                      ? null
                      : viewModel.generateDocumentation,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: state.isLoading
                      ? Container(
                          width: 24,
                          height: 24,
                          padding: const EdgeInsets.all(2.0),
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        )
                      : const Icon(Icons.rocket_launch_rounded),
                  label: Text(
                    state.isLoading
                        ? 'Generating...'
                        : 'Generate Documentation',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
