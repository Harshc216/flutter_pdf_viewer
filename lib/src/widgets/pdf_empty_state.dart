import 'package:flutter/material.dart';

class PdfEmptyState extends StatelessWidget {
  const PdfEmptyState({super.key, this.message = 'No PDF files found'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.picture_as_pdf_outlined, size: 72),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
