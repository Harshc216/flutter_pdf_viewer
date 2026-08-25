import 'package:flutter/material.dart';
import 'package:flutter_pdf_viewer/flutter_pdf_viewer.dart';

class PdfViewScreen extends StatelessWidget {
  const PdfViewScreen({
    super.key,
    required this.pdf,
  });

  final PdfFileModel pdf;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          pdf.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: PdfViewerWidget(
        filePath: pdf.path,
      ),
    );
  }
}
