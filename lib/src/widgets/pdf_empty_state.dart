import 'package:flutter/material.dart';

class PdfEmptyState extends StatelessWidget {
  const PdfEmptyState({
    super.key,
    this.message = 'No PDF files found',
    this.onPickPdf,
    this.onCreateSample,
  });

  final String message;
  final VoidCallback? onPickPdf;
  final VoidCallback? onCreateSample;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.picture_as_pdf_outlined, size: 72, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
                if (onPickPdf != null || onCreateSample != null) ...[
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      if (onPickPdf != null)
                        FilledButton.icon(
                          onPressed: onPickPdf,
                          icon: const Icon(Icons.folder_open),
                          label: const Text('Pick PDF File'),
                        ),
                      if (onCreateSample != null)
                        OutlinedButton.icon(
                          onPressed: onCreateSample,
                          icon: const Icon(Icons.note_add_outlined),
                          label: const Text('Add Demo PDF'),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

