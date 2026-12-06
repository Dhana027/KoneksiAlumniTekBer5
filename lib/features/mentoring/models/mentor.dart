/// Data mentor dari view `public.mentor_directory`.
/// View ini hanya menampilkan alumni yang membuka mentoring
/// (`is_available = true`) atau profil mentor milik sendiri.
class Mentor {
  const Mentor({
    required this.id,
    required this.fullName,
    this.jobTitle,
    this.company,
    this.city,
    this.bio,
    this.avatarPath,
    this.departmentName,
    this.graduationYear,
    this.skills = const [],
    this.headline = '',
    this.description = '',
    this.topics = const [],
    this.isAvailable = false,
  });

  /// Kolom yang diambil dari `mentor_directory`.
  static const String columns =
      'id, full_name, job_title, company, city, bio, avatar_path, '
      'department_name, graduation_year, skills, mentor_headline, '
      'mentor_description, topics, is_available';

  final String id;
  final String fullName;
  final String? jobTitle;
  final String? company;
  final String? city;
  final String? bio;
  final String? avatarPath;
  final String? departmentName;
  final int? graduationYear;
  final List<String> skills;
  final String headline;
  final String description;
  final List<String> topics;
  final bool isAvailable;

  /// Contoh: "Product Manager di Tokopedia".
  String get roleLine {
    final job = jobTitle?.trim() ?? '';
    final comp = company?.trim() ?? '';
    if (job.isNotEmpty && comp.isNotEmpty) return '$job di $comp';
    if (job.isNotEmpty) return job;
    if (comp.isNotEmpty) return comp;
    return 'Alumni SI ITS';
  }

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  factory Mentor.fromMap(Map<String, dynamic> map) {
    return Mentor(
      id: map['id'] as String,
      fullName: (map['full_name'] as String?)?.trim().isNotEmpty == true
          ? map['full_name'] as String
          : 'Tanpa nama',
      jobTitle: map['job_title'] as String?,
      company: map['company'] as String?,
      city: map['city'] as String?,
      bio: map['bio'] as String?,
      avatarPath: map['avatar_path'] as String?,
      departmentName: map['department_name'] as String?,
      graduationYear: (map['graduation_year'] as num?)?.toInt(),
      skills: _stringList(map['skills']),
      headline: (map['mentor_headline'] as String?) ?? '',
      description: (map['mentor_description'] as String?) ?? '',
      topics: _stringList(map['topics']),
      isAvailable: (map['is_available'] as bool?) ?? false,
    );
  }

  static List<String> _stringList(dynamic value) {
    if (value is List) {
      return value
          .where((e) => e != null)
          .map((e) => e.toString())
          .where((e) => e.trim().isNotEmpty)
          .toList();
    }
    return const [];
  }
}
