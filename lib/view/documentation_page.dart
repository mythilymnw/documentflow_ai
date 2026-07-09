import 'package:docuflow_ai/model/documentation_model.dart';
import 'package:docuflow_ai/model/feature_model.dart';
import 'package:docuflow_ai/model/screen_model.dart';
import 'package:docuflow_ai/model/user_guidance_model.dart';
import 'package:docuflow_ai/viewmodel/documentation_viewmodel.dart';
import 'package:docuflow_ai/widgets/documentation_header.dart';
import 'package:docuflow_ai/widgets/feature_card.dart';
import 'package:docuflow_ai/widgets/info_box.dart';
import 'package:docuflow_ai/widgets/responsive_layout.dart';
import 'package:docuflow_ai/widgets/screen_section.dart';
import 'package:docuflow_ai/widgets/section_header.dart';
import 'package:docuflow_ai/widgets/table_of_contents.dart';
import 'package:docuflow_ai/widgets/workflow_timeline.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:docuflow_ai/service/documentation_creation_service.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:io';

class DocumentationPage extends ConsumerStatefulWidget {
  final DocumentationModel documentation;

  const DocumentationPage({super.key, required this.documentation});

  @override
  ConsumerState<DocumentationPage> createState() => _DocumentationPageState();
}

class _DocumentationPageState extends ConsumerState<DocumentationPage> {
  final _sectionKeys = {
    'Overview': GlobalKey(),
    'Workflow': GlobalKey(),
    'Features': GlobalKey(),
    'Screens': GlobalKey(),
    'User Guidance': GlobalKey(),
  };

  bool _isExporting = false;

  Future<void> _exportToPdf() async {
    setState(() => _isExporting = true);
    try {
      final pdfService = ref.read(documentationCreationServiceProvider);
      final pdfBytes = await pdfService.createPdf(widget.documentation);

      final fileName = '${widget.documentation.applicationName}_Documentation.pdf';
      
      if (kIsWeb) {
        // For web, use the printing dialog
        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => pdfBytes,
          name: fileName,
        );
      } else {
        // For desktop/mobile, save to file using file_picker
        final outputFile = await FilePicker.platform.saveFile(
          dialogTitle: 'Save PDF',
          fileName: fileName,
          allowedExtensions: ['pdf'],
          type: FileType.custom,
        );

        if (outputFile != null) {
          final file = File(outputFile);
          await file.writeAsBytes(pdfBytes);
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('PDF saved successfully: $outputFile'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 4),
              ),
            );
          }
        } else {
          // User cancelled the save dialog
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('PDF export cancelled'),
                backgroundColor: Colors.grey,
              ),
            );
          }
        }
      }
    } on pw.TooManyPagesException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('The generated document is too large for a single PDF export with the current layout.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      debugPrint('PDF export error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export PDF: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLargeScreen = MediaQuery.of(context).size.width > 1200;
    final tableOfContents = TableOfContents(sectionKeys: _sectionKeys);

    final workflowSteps = widget.documentation.workflow?.toList() ?? [];
    final features = widget.documentation.features?.toList() ?? [];
    final screens = widget.documentation.screens?.toList() ?? [];
    final userGuidance = widget.documentation.userGuidance?.toList() ?? [];

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SingleChildScrollView(
        child: ResponsiveLayout(
          maxWidth: 1400,
          child: Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DocumentationHeader(
                        applicationName: widget.documentation.applicationName,
                        onExport: _isExporting ? null : _exportToPdf,
                        isExporting: _isExporting,
                      ),
                      if (!isLargeScreen) ...[
                        const SectionHeader(icon: Icons.list_alt, title: 'Table of Contents'),
                        tableOfContents,
                        const SizedBox(height: 24),
                      ],
                      _buildSection('Overview',
                          child: InfoBox(
                            title: 'Application Overview',
                            content: _buildSummary(widget.documentation),
                            type: InfoBoxType.info,
                          )),
                      if (workflowSteps.isNotEmpty)
                        _buildSection('Workflow', child: WorkflowTimeline(workflowSteps: workflowSteps)),
                      if (features.isNotEmpty)
                        _buildSection('Features', child: _buildFeaturesGrid(features)),
                      if (screens.isNotEmpty)
                        _buildSection('Screens', child: _buildScreensSections(screens)),
                      if (userGuidance.isNotEmpty)
                        _buildSection('User Guidance', child: _buildUserGuidance(userGuidance)),
                      const SizedBox(height: 64),
                    ],
                  ),
                ),
                if (isLargeScreen)
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 48.0, top: 150),
                      child: tableOfContents,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, {required Widget child}) {
    return Padding(
      key: _sectionKeys[title],
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(icon: _getIconForSection(title), title: title),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildFeaturesGrid(List<FeatureModel> features) {
    final colors = [Colors.blue, Colors.green, Colors.orange, Colors.purple, Colors.red];
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 800 ? 2 : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 24,
            mainAxisSpacing: 24,
            childAspectRatio: crossAxisCount > 1 ? 1.8 : 1.6,
          ),
          itemCount: features.length,
          itemBuilder: (context, index) {
            final feature = features[index];
            return FeatureCard(
              featureName: feature.featureName,
              description: feature.description,
              borderColor: colors[index % colors.length],
            );
          },
        );
      },
    );
  }

  Widget _buildScreensSections(List<ScreenModel> screens) {
    return Column(
      children: screens.map((screen) => ScreenSection(screen: screen)).toList(),
    );
  }

  Widget _buildUserGuidance(List<UserGuidanceModel> guidance) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const InfoBox(
          title: 'Getting Started',
          content: 'This section provides a guided walkthrough of the application\'s primary functions. Follow these recommendations to familiarize yourself with the core user journey.',
          type: InfoBoxType.tip,
        ),
        const SizedBox(height: 24),
        if (guidance.isNotEmpty)
          _buildGuidanceCard(
            guidance.first,
            'First Things First',
            InfoBoxType.info,
          ),
        if (guidance.length > 1)
          _buildGuidanceCard(
            guidance[1],
            'Recommended Next Step',
            InfoBoxType.success,
          ),
        if (guidance.length > 2) ...[
          const SizedBox(height: 24),
          const SectionHeader(icon: Icons.rule, title: 'Best Practices'),
          ...guidance.sublist(2).map(
                (g) => Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: InfoBox(
                    title: g.title,
                    content: '${g.instruction}\n\nExpected Result: ${g.expectedResult}',
                    type: InfoBoxType.info,
                  ),
                ),
              ),
        ]
      ],
    );
  }

  Widget _buildGuidanceCard(UserGuidanceModel guidance, String title, InfoBoxType type) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: InfoBox(
        title: title,
        content: 'Action: ${guidance.title}\n\n${guidance.instruction}\n\nResult: ${guidance.expectedResult}',
        type: type,
      ),
    );
  }

  String _buildSummary(DocumentationModel doc) {
    return 'Welcome to the documentation for ${doc.applicationName}. This document provides a comprehensive overview of the application...';
  }

  IconData _getIconForSection(String title) {
    switch (title) {
      case 'Overview':
        return Icons.remove_red_eye_outlined;
      case 'Workflow':
        return Icons.route_outlined;
      case 'Features':
        return Icons.star_border_outlined;
      case 'Screens':
        return Icons.layers_outlined;
      case 'User Guidance':
        return Icons.lightbulb_outline;
      case 'Table of Contents':
        return Icons.list_alt;
      default:
        return Icons.article_outlined;
    }
  }
}