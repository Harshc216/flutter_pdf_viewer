import 'package:flutter/material.dart';
import 'package:flutter_pdf_viewer/flutter_pdf_viewer.dart';

class PdfFavoritesScreen extends StatelessWidget {
  const PdfFavoritesScreen({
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
    final files = controller.favorites;

    if (files.isEmpty) {
      return const PdfEmptyState(
        message: 'No favorite PDFs',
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
