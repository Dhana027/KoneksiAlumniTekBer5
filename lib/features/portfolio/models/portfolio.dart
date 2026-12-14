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

  String? get categoryLabel => category.isEmpty ? null : category;

  int get displayYear => (startedOn ?? createdAt).year;

  List<String> get skillLabels => technologies;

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

  String? get statusLabel {
    if (finishedOn != null) return 'Selesai';
    if (startedOn != null) return 'Berjalan';
    return null;
  }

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
