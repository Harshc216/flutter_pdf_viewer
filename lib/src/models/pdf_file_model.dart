class PdfFileModel {
  final String path;
  final String name;
  final int size;
  final DateTime modifiedDate;
  final bool isFavorite;
  final DateTime? lastOpened;

  const PdfFileModel({
    required this.path,
    required this.name,
    required this.size,
    required this.modifiedDate,
    this.isFavorite = false,
    this.lastOpened,
  });

  PdfFileModel copyWith({
    String? path,
    String? name,
    int? size,
    DateTime? modifiedDate,
    bool? isFavorite,
    DateTime? lastOpened,
  }) {
    return PdfFileModel(
      path: path ?? this.path,
      name: name ?? this.name,
      size: size ?? this.size,
      modifiedDate: modifiedDate ?? this.modifiedDate,
      isFavorite: isFavorite ?? this.isFavorite,
      lastOpened: lastOpened ?? this.lastOpened,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'path': path,
      'name': name,
      'size': size,
      'modifiedDate': modifiedDate.toIso8601String(),
      'isFavorite': isFavorite,
      'lastOpened': lastOpened?.toIso8601String(),
    };
  }

  factory PdfFileModel.fromJson(Map<String, dynamic> json) {
    return PdfFileModel(
      path: json['path'] as String,
      name: json['name'] as String,
      size: json['size'] as int,
      modifiedDate: DateTime.parse(json['modifiedDate'] as String),
      isFavorite: json['isFavorite'] as bool? ?? false,
      lastOpened: json['lastOpened'] == null
          ? null
          : DateTime.parse(json['lastOpened'] as String),
    );
  }
}