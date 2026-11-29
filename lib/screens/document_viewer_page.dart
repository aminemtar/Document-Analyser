import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import '../models/doc_item.dart';
import '../services/document_text_extractor.dart';
import '../theme/app_theme.dart';

/// Read-only access to the original file stored in the user's library.
/// Analysis remains a separate action so opening a file never triggers AI.
class DocumentViewerPage extends StatefulWidget {
  final DocItem document;
  final VoidCallback onAnalyze;
  const DocumentViewerPage(
      {super.key, required this.document, required this.onAnalyze});

  @override
  State<DocumentViewerPage> createState() => _DocumentViewerPageState();
}

class _DocumentViewerPageState extends State<DocumentViewerPage> {
  PdfControllerPinch? _pdfController;
  Future<String>? _textFuture;
  int _imageIndex = 0;

  DocItem get doc => widget.document;
  bool get isPdf => doc.type.toUpperCase() == 'PDF';
  bool get isScan => doc.type.toUpperCase() == 'SCAN';
  List<String> get imagePaths => doc.imagePaths
      .where((path) => File(path).existsSync())
      .toList();

  @override
  void initState() {
    super.initState();
    if (isPdf && doc.path != null && File(doc.path!).existsSync()) {
      _pdfController =
          PdfControllerPinch(document: PdfDocument.openFile(doc.path!));
    } else if (!isScan && doc.path != null) {
      _textFuture = DocumentTextExtractor.extract(doc.path!, doc.type);
    } else if (isScan && doc.path != null) {
      _textFuture = DocumentTextExtractor.extract(doc.path!, doc.type);
    }
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(doc.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Analyze with AI',
            onPressed: widget.onAnalyze,
            icon: const Icon(Icons.auto_awesome_rounded),
          ),
        ],
      ),
      body: Column(children: [
        Expanded(child: _content()),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: widget.onAnalyze,
                icon: const Icon(Icons.auto_awesome_rounded),
                label: const Text('Analyze with AI'),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _content() {
    if (isPdf) {
      if (_pdfController == null) return _unavailable();
      return PdfViewPinch(
        controller: _pdfController!,
        builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
          options: const DefaultBuilderOptions(),
          documentLoaderBuilder: (_) =>
              const Center(child: CircularProgressIndicator()),
          pageLoaderBuilder: (_) =>
              const Center(child: CircularProgressIndicator()),
          errorBuilder: (_, error) => _error(error.toString()),
        ),
      );
    }
    if (imagePaths.isNotEmpty) return _images();
    if (_textFuture != null) {
      return FutureBuilder<String>(
        future: _textFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) return _error(snapshot.error.toString());
          final content = snapshot.data ?? '';
          if (content.isEmpty) return _unavailable();
          return SelectionArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(content,
                    style: TextStyle(
                        color: navy, fontSize: 15, height: 1.65)),
              ),
            ),
          );
        },
      );
    }
    return _unavailable();
  }

  Widget _images() => Column(children: [
        Expanded(
          child: PageView.builder(
            itemCount: imagePaths.length,
            onPageChanged: (index) => setState(() => _imageIndex = index),
            itemBuilder: (context, index) => InteractiveViewer(
              minScale: 0.8,
              maxScale: 5,
              child: Center(
                child: Image.file(
                  File(imagePaths[index]),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => _unavailable(),
                ),
              ),
            ),
          ),
        ),
        if (imagePaths.length > 1)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text('Page ${_imageIndex + 1} of ${imagePaths.length}',
                style: TextStyle(color: muted, fontWeight: FontWeight.w600)),
          ),
      ]);

  Widget _unavailable() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.insert_drive_file_outlined, size: 42, color: muted),
            const SizedBox(height: 12),
            Text('Original file is not available on this device.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, height: 1.4)),
          ]),
        ),
      );

  Widget _error(String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text('Could not open this file: $message',
              style: TextStyle(color: muted), textAlign: TextAlign.center),
        ),
      );
}
