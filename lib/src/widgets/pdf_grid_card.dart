import 'package:flutter/material.dart';

import '../core/constants/pdf_constants.dart';
import '../models/pdf_file_model.dart';

class PdfGridCard extends StatelessWidget {
  const PdfGridCard({
    super.key,
    required this.pdf,
    this.onTap,
    this.onFavorite,
  });

  final PdfFileModel pdf;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PdfConstants.cardRadius),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(PdfConstants.cardRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: Stack(
                    children: [
                      const Icon(
                        Icons.picture_as_pdf,
                        size: 64,
                        color: Colors.red,
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: IconButton(
                          onPressed: onFavorite,
                          icon: Icon(
                            pdf.isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                pdf.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
