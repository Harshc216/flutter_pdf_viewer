import 'package:flutter/material.dart';
import 'package:flutter_pdf_viewer/flutter_pdf_viewer.dart';

class PdfRecentScreen extends StatelessWidget {
  const PdfRecentScreen({
    super.key,
    required this.controller,
    required this.onPdfTap,
    required this.onMore,
  });

  final PdfLibraryController controller;

  final ValueChanged<PdfFileModel> onPdfTap;
  final ValueChanged<PdfFileModel> onMore;

  @override
  Widget build(BuildContext context) {
    final files = controller.recentFiles;

    if (files.isEmpty) {
      return const PdfEmptyState(
        message: 'No recently opened PDFs',
      );
    }

    return ListView.separated(
      itemCount: files.length,
      separatorBuilder: (_, _) {
        return const Divider(
          height: 1,
        );
      },

      itemBuilder: (context, index) {
        final pdf = files[index];

        return PdfListTile(
          pdf: pdf,
          onTap: () => onPdfTap(pdf),
          onFavorite: () {
            controller.toggleFavorite(pdf);
          },
          onMore: () => onMore(pdf),
        );
      },
    );
  }
}
