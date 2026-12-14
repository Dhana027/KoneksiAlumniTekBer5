/// Satu item portofolio milik pengguna (tabel `public.portfolios`).
///
/// Kolom yang dipakai sesuai SQL: id, user_id, title, description,
/// project_role, project_url, started_on, finished_on, category, team,
/// tools, technologies (keahlian), is_published, is_featured, created_at.
class Portfolio {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String? projectRole;
  final String? projectUrl;
  final DateTime? startedOn;
  final DateTime? finishedOn;
  final String category;
  final String? team;
  final List<String> tools;

  /// Keahlian yang digunakan (kolom `technologies`, tanpa kategori).
  final List<String> technologies;
  final bool isPublished;
  final bool isFeatured;
  final DateTime createdAt;

  const Portfolio({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.projectRole,
    required this.projectUrl,
    required this.startedOn,
    required this.finishedOn,
    required this.technologies,
    this.category = 'Lainnya',
    this.team,
    this.tools = const [],
    required this.isPublished,
    required this.isFeatured,
    required this.createdAt,
  });

  static const List<String> _knownCategories = [
    'UI/UX',
    'Web Dev',
    'Mobile Dev',
    'Data',
    'Lainnya',
  ];

  factory Portfolio.fromMap(Map<String, dynamic> map) {
    var technologies = ((map['technologies'] as List?) ?? const [])
        .map((item) => item.toString())
        .toList();
    var category = (map['category'] as String?)?.trim() ?? '';
    // Data lama: kategori disimpan sebagai elemen pertama `technologies`
    // dan kolom `category` belum ada. Pisahkan tanpa membuang keahlian.
    if (!map.containsKey('category') &&
        technologies.isNotEmpty &&
        _knownCategories.contains(technologies.first)) {
      category = technologies.first;
      technologies = technologies.sublist(1);
    }
    return Portfolio(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      projectRole: map['project_role'] as String?,
      projectUrl: map['project_url'] as String?,
      startedOn: _parseDate(map['started_on']),
      finishedOn: _parseDate(map['finished_on']),
      technologies: technologies,
      category: category.isEmpty ? 'Lainnya' : category,
      team: (map['team'] as String?)?.trim().isEmpty ?? true
          ? null
          : (map['team'] as String).trim(),
      tools: ((map['tools'] as List?) ?? const [])
          .map((item) => item.toString())
          .toList(),
      isPublished: (map['is_published'] as bool?) ?? false,
      isFeatured: (map['is_featured'] as bool?) ?? false,
      createdAt: _parseDate(map['created_at']) ?? DateTime.now(),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  /// Label kategori pada kartu (UI/UX, Web Dev, Data, ...), dari kolom
  /// `category`. Kategori tidak lagi diambil dari daftar keahlian.
  String? get categoryLabel => category.isEmpty ? null : category;

  /// Tahun yang tampil di kartu: tahun mulai proyek, atau tahun dibuat.
  int get displayYear => (startedOn ?? createdAt).year;

  /// Daftar keahlian untuk chip di screen detail (seluruh `technologies`).
  List<String> get skillLabels => technologies;

  /// Periode proyek, misalnya "Feb — Mei 2025". Null jika tanggal kosong.
  String? get periodLabel {
    final start = startedOn;
    final end = finishedOn;
    if (start == null && end == null) return null;
    if (start == null) return '${_monthNames[end!.month - 1]} ${end.year}';
    if (end == null) {
      return '${_monthNames[start.month - 1]} ${start.year} — Sekarang';
    }
    final startMonth = _monthNames[start.month - 1];
    final endMonth = _monthNames[end.month - 1];
    if (start.year == end.year) return '$startMonth — $endMonth ${end.year}';
    return '$startMonth ${start.year} — $endMonth ${end.year}';
  }

  /// Status proyek diturunkan dari tanggal: ada tanggal selesai berarti
  /// "Selesai", hanya ada tanggal mulai berarti "Berjalan".
  String? get statusLabel {
    if (finishedOn != null) return 'Selesai';
    if (startedOn != null) return 'Berjalan';
    return null;
  }

  /// Tautan proyek tanpa awalan http(s), misalnya "figma.com/file/konek-si".
  String? get displayProjectUrl {
    final url = projectUrl?.trim();
    if (url == null || url.isEmpty) return null;
    return url.replaceFirst(RegExp(r'^https?://'), '').replaceFirst(RegExp(r'/$'), '');
  }

  static const List<String> _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
}

/// Filter pada screen Portofolio saya (chip Semua / Proyek / Desain).
///
/// "Desain" ditentukan dari kategori, keahlian, peran, atau judul. Selain itu
/// dianggap "Proyek". Ubah `_designKeywords` jika kelompok menyepakati aturan lain.
enum PortfolioFilter {
  all('Semua'),
  project('Proyek'),
  design('Desain');

  final String label;
  const PortfolioFilter(this.label);

  static const Set<String> _designKeywords = {
    'ui',
    'ux',
    'design',
    'desain',
    'figma',
  };

  bool matches(Portfolio portfolio) {
    switch (this) {
      case PortfolioFilter.all:
        return true;
      case PortfolioFilter.design:
        return _isDesign(portfolio);
      case PortfolioFilter.project:
        return !_isDesign(portfolio);
    }
  }

  static bool _isDesign(Portfolio portfolio) {
    final text = [
      portfolio.category,
      ...portfolio.technologies,
      portfolio.projectRole ?? '',
      portfolio.title,
    ].join(' ').toLowerCase();
    final words = text.split(RegExp(r'[^a-z]+'));
    return words.any(_designKeywords.contains);
  }
}
