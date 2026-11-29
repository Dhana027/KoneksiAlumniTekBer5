/// Satu item portofolio milik pengguna (tabel `public.portfolios`).
///
/// Kolom yang dipakai sesuai SQL: id, user_id, title, description,
/// project_role, project_url, started_on, finished_on, technologies,
/// is_published, is_featured, created_at.
class Portfolio {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String? projectRole;
  final String? projectUrl;
  final DateTime? startedOn;
  final DateTime? finishedOn;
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
    required this.isPublished,
    required this.isFeatured,
    required this.createdAt,
  });

  factory Portfolio.fromMap(Map<String, dynamic> map) {
    return Portfolio(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      projectRole: map['project_role'] as String?,
      projectUrl: map['project_url'] as String?,
      startedOn: _parseDate(map['started_on']),
      finishedOn: _parseDate(map['finished_on']),
      technologies: ((map['technologies'] as List?) ?? const [])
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

  /// Label kategori pada kartu (UI/UX, Web Dev, Data, ...).
  /// Tabel tidak punya kolom kategori, jadi dipakai teknologi pertama,
  /// lalu peran di proyek sebagai cadangan.
  String? get categoryLabel {
    if (technologies.isNotEmpty) return technologies.first;
    final role = projectRole?.trim();
    if (role != null && role.isNotEmpty) return role;
    return null;
  }

  /// Tahun yang tampil di kartu: tahun mulai proyek, atau tahun dibuat.
  int get displayYear => (startedOn ?? createdAt).year;

  /// Daftar teknologi/keahlian untuk chip di screen detail.
  /// Elemen pertama `technologies` dipakai sebagai kategori (lihat
  /// [categoryLabel]), sisanya tampil sebagai keahlian.
  List<String> get skillLabels =>
      technologies.length > 1 ? technologies.sublist(1) : const [];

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
/// CATATAN: tabel `portfolios` belum punya kolom kategori, jadi "Desain"
/// ditentukan dari kata kunci pada teknologi, peran, atau judul. Selain itu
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
      ...portfolio.technologies,
      portfolio.projectRole ?? '',
      portfolio.title,
    ].join(' ').toLowerCase();
    final words = text.split(RegExp(r'[^a-z]+'));
    return words.any(_designKeywords.contains);
  }
}
