import 'package:flutter/material.dart';
import 'package:flutter_pdf_viewer/flutter_pdf_viewer.dart';

class PdfDetailsScreen extends StatelessWidget {
  const PdfDetailsScreen({
    super.key,
    required this.pdf,
    required this.controller,
  });

  final PdfFileModel pdf;
  final PdfLibraryController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(
            Icons.picture_as_pdf,
            size: 100,
            color: Colors.red,
          ),
          const SizedBox(height: 24),
          _InfoTile(
            title: 'Name',
            value: pdf.name,
          ),
          _InfoTile(
            title: 'Size',
            value: PdfFormatUtils.formatFileSize(
              pdf.size,
            ),
          ),
          _InfoTile(
            title: 'Modified',
            value: PdfFormatUtils.formatDate(
              pdf.modifiedDate,
            ),
          ),
          _InfoTile(
            title: 'Favorite',
            value: pdf.isFavorite ? 'Yes' : 'No',
          ),
          _InfoTile(
            title: 'Path',
            value: pdf.path,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {
              controller.toggleFavorite(pdf);

              Navigator.pop(context);
            },
            icon: Icon(
              pdf.isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
            ),
            label: Text(
              pdf.isFavorite
                  ? 'Remove Favorite'
                  : 'Add Favorite',
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 18,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .labelLarge,
          ),
          const SizedBox(height: 5),
          SelectableText(
            value,
            style: Theme.of(context)
                .textTheme
                .bodyLarge,
          ),
        ],
      ),
    );
  }
}
