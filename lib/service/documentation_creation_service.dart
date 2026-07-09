import 'package:docuflow_ai/model/documentation_model.dart';
import 'package:docuflow_ai/model/feature_model.dart';
import 'package:docuflow_ai/model/screen_model.dart';
import 'package:docuflow_ai/model/user_guidance_model.dart';
import 'package:docuflow_ai/model/workflow_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

final documentationCreationServiceProvider = Provider<DocumentationCreationService>((ref) {
  return DocumentationCreationServiceImpl();
});

abstract class DocumentationCreationService {
  Future<Uint8List> createPdf(DocumentationModel documentation);
}

class DocumentationCreationServiceImpl implements DocumentationCreationService {
  @override
  Future<Uint8List> createPdf(DocumentationModel documentation) async {
    final pdf = pw.Document();
    pw.ThemeData? theme;

    try {
      final font = await rootBundle.load("assets/fonts/NotoSans-Regular.ttf");
      final boldFont = await rootBundle.load("assets/fonts/NotoSans-Bold.ttf");
      theme = pw.ThemeData.withFont(
        base: pw.Font.ttf(font),
        bold: pw.Font.ttf(boldFont),
      );
      debugPrint("Successfully loaded custom fonts for PDF generation.");
    } catch (e) {
      debugPrint('--- FONT LOADING FAILED: $e ---');
      debugPrint('Falling back to default PDF font. Unicode characters may not render correctly.');
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        maxPages: 10000,
        header: (context) => _buildHeader(documentation),
        footer: (context) => _buildFooter(context),
        build: (context) => [
          _buildSection(
            title: 'Overview',
            child: pw.Paragraph(text: _sanitizeText(_buildSummary(documentation))),
          ),
          if (documentation.workflow?.isNotEmpty == true)
            _buildSection(
              title: 'Application Workflow',
              child: _buildWorkflow(documentation),
            ),
          if (documentation.features?.isNotEmpty == true)
            _buildSection(
              title: 'Key Features',
              child: _buildFeatures(documentation),
            ),
          if (documentation.screens?.isNotEmpty == true)
            _buildSection(
              title: 'Screens',
              child: _buildScreens(documentation),
            ),
          if (documentation.userGuidance?.isNotEmpty == true)
            _buildSection(
              title: 'User Guidance',
              child: _buildUserGuidance(documentation),
            ),
        ],
      ),
    );

    return pdf.save();
  }

  String _sanitizeText(String text) {
    return text.replaceAll('●', '- ').replaceAll('▪', '- ').replaceAll('■', '- ');
  }

  pw.Widget _buildHeader(DocumentationModel doc) {
    return pw.Container(
      alignment: pw.Alignment.centerLeft,
      margin: const pw.EdgeInsets.only(bottom: 20.0),
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey, width: 1.5)),
      ),
      child: pw.Text(
        doc.applicationName,
        style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
      ),
    );
  }
  
  pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 10.0),
      child: pw.Text(
        'Page ${context.pageNumber} of ${context.pagesCount}',
        style: const pw.TextStyle(color: PdfColors.grey),
      ),
    );
  }

  String _buildSummary(DocumentationModel doc) {
    return 'This document provides a comprehensive overview of the ${doc.applicationName} application...';
  }

  pw.Widget _buildSection({required String title, required pw.Widget child}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Header(
          level: 1,
          text: title,
          textStyle: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 10),
        child,
        pw.SizedBox(height: 30),
      ],
    );
  }

  pw.Widget _buildWorkflow(DocumentationModel doc) {
    final workflow = doc.workflow?.toList() ?? <WorkflowModel>[];
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: workflow.map((step) {
        return pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 8),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(width: 20, child: pw.Text('- ')),
              pw.Expanded(child: pw.Text(_sanitizeText(step.description))),
            ],
          ),
        );
      }).toList(),
    );
  }

  pw.Widget _buildFeatures(DocumentationModel doc) {
    final features = doc.features?.toList() ?? <FeatureModel>[];
    return pw.Wrap(
      spacing: 20,
      runSpacing: 20,
      children: features.map((feature) {
        return pw.SizedBox(
          width: 220,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(feature.featureName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text(_sanitizeText(feature.description)),
            ],
          ),
        );
      }).toList(),
    );
  }

  pw.Widget _buildScreens(DocumentationModel doc) {
    final screens = doc.screens?.toList() ?? <ScreenModel>[];
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: screens.map((screen) {
        return pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 15),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(screen.screenName, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.Divider(height: 10),
            ],
          ),
        );
      }).toList(),
    );
  }

  pw.Widget _buildUserGuidance(DocumentationModel doc) {
    final userGuidance = doc.userGuidance?.toList() ?? <UserGuidanceModel>[];
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: userGuidance.map((guidance) {
        return pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 12),
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColors.blue50,
            borderRadius: pw.BorderRadius.circular(5),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(guidance.title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Text(_sanitizeText(guidance.instruction)),
              pw.SizedBox(height: 5),
              pw.Text('Expected Result: ${_sanitizeText(guidance.expectedResult)}', style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
            ],
          ),
        );
      }).toList(),
    );
  }
}