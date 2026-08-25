import 'package:flutter/material.dart';
import 'package:flutter_pdf_viewer/flutter_pdf_viewer.dart';

class PdfMoreSheet extends StatelessWidget {
  const PdfMoreSheet({
    super.key,
    required this.pdf,
    required this.controller,
    required this.onOpen,
    required this.onDetails,
  });

  final PdfFileModel pdf;
  final PdfLibraryController controller;

  final VoidCallback onOpen;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(
              Icons.open_in_new,
            ),
            title: const Text('Open'),
            onTap: onOpen,
          ),
          ListTile(
            leading: Icon(
              pdf.isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
            ),
            title: Text(
              pdf.isFavorite
                  ? 'Remove Favorite'
                  : 'Add Favorite',
            ),
            onTap: () async {
              await controller.toggleFavorite(pdf);

              if (context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.info_outline,
            ),
            title: const Text('Details'),
            onTap: onDetails,
          ),
          ListTile(
            leading: const Icon(
              Icons.delete_outline,
            ),
            title: const Text('Delete'),
            onTap: () async {
              final confirmed =
                  await _showDeleteDialog(context);

              if (!confirmed) {
                return;
              }

              await controller.delete(pdf);

              if (context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  Future<bool> _showDeleteDialog(
    BuildContext context,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Delete PDF?',
          ),
          content: Text(
            'Delete "${pdf.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }
}
