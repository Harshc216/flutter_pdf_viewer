import 'package:flutter/material.dart';

import '../core/utils/pdf_format_utils.dart';
import '../models/pdf_file_model.dart';

class PdfListTile extends StatelessWidget {
  const PdfListTile({
    super.key,
    required this.pdf,
    this.onTap,
    this.onFavorite,
    this.onMore,
  });

  final PdfFileModel pdf;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
      title: Text(pdf.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${PdfFormatUtils.formatFileSize(pdf.size)} • '
        '${PdfFormatUtils.formatDate(pdf.modifiedDate)}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onFavorite,
            icon: Icon(pdf.isFavorite ? Icons.favorite : Icons.favorite_border),
          ),
          IconButton(onPressed: onMore, icon: const Icon(Icons.more_vert)),
        ],
      ),
    );
  }
}
