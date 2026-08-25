import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

class PdfViewerWidget extends StatelessWidget {
  const PdfViewerWidget({
    super.key,
    required this.filePath,
  });

  final String filePath;

  @override
  Widget build(BuildContext context) {
    return PdfViewer.file(
      filePath,
    );
  }
}
