class AcademicOptions {
  static const years = ['2023', '2024', '2025', '2026'];
  static const departmentCode = 'SI';
  static const departmentName = 'Sistem Informasi';
  static const departments = [
    {'code': departmentCode, 'name': departmentName},
  ];

  static bool isYear(String field) =>
      ['entry_year', 'graduation_year', 'year'].contains(field);
}
