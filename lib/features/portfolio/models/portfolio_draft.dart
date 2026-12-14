import 'dart:typed_data';

class PortfolioCategories {
  PortfolioCategories._();

  static const List<String> all = [
    'UI/UX',
    'Web Dev',
    'Mobile Dev',
    'Data',
    'Lainnya',
  ];

  static List<String> withCurrent(String? current) {
    if (current == null || current.isEmpty || all.contains(current)) return all;
    return [current, ...all];
  }
}

class PortfolioDraft {
  final String title;
  final String description;
  final String category;
  final DateTime? startedOn;
  final DateTime? finishedOn;
  final String? projectRole;
  final String? projectUrl;

  /// Keahlian yang digunakan (kolom `technologies`). Kategori TIDAK lagi
  /// dicampur ke daftar ini; kategori punya kolom `category` sendiri.
  final List<String> skills;

  /// Nama/keterangan tim (kolom `team`). Null = tidak diubah saat update.
  final String? team;

  /// Daftar tools (kolom `tools`). Null = tidak diubah saat update.
  final List<String>? tools;

  const PortfolioDraft({
    required this.title,
    required this.description,
    required this.category,
    this.startedOn,
    this.finishedOn,
    this.projectRole,
    this.projectUrl,
    this.skills = const [],
    this.team,
    this.tools,
  });

  List<String> get technologies => skills;
}

class PortfolioImageUpload {
  final String fileName;
  final Uint8List bytes;

  final String mimeType;

  const PortfolioImageUpload({
    required this.fileName,
    required this.bytes,
    required this.mimeType,
  });

  int get sizeInBytes => bytes.length;

  String get extension => mimeType == 'image/png' ? 'png' : 'jpg';
}
