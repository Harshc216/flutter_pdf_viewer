import 'package:flutter/material.dart';

import '../core/enums/pdf_view_type.dart';

class PdfViewToggle extends StatelessWidget {
  const PdfViewToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final PdfViewType value;
  final ValueChanged<PdfViewType> onChanged;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        onChanged(
          value == PdfViewType.list ? PdfViewType.grid : PdfViewType.list,
        );
      },
      icon: Icon(value == PdfViewType.list ? Icons.grid_view : Icons.view_list),
    );
  }
}
