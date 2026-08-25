import 'package:flutter/material.dart';

import '../core/enums/pdf_sort_type.dart';

class PdfSortMenu extends StatelessWidget {
  const PdfSortMenu({super.key, required this.value, required this.onChanged});

  final PdfSortType value;
  final ValueChanged<PdfSortType> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<PdfSortType>(
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (context) {
        return const [
          PopupMenuItem(
            value: PdfSortType.nameAscending,
            child: Text('Name A-Z'),
          ),
          PopupMenuItem(
            value: PdfSortType.nameDescending,
            child: Text('Name Z-A'),
          ),
          PopupMenuItem(value: PdfSortType.dateNewest, child: Text('Newest')),
          PopupMenuItem(value: PdfSortType.dateOldest, child: Text('Oldest')),
          PopupMenuItem(value: PdfSortType.sizeLargest, child: Text('Largest')),
          PopupMenuItem(
            value: PdfSortType.sizeSmallest,
            child: Text('Smallest'),
          ),
        ];
      },
      child: const Icon(Icons.sort),
    );
  }
}
