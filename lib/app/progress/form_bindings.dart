bool meetsPasswordLength(String password) => password.length >= 8;

bool meetsPasswordComposition(String password) =>
    RegExp(r'[A-Za-z]').hasMatch(password) && RegExp(r'\d').hasMatch(password);

/// Urutan field mengikuti layer setiap form dalam Figma final.
const formFields = <String, List<String>>{
  'AUTH-03': ['full_name', 'email', 'password'],
  'AUTH-04': ['full_name', 'email', 'password'],
  'AUTH-05': ['email'],
  'AUTH-08': ['full_name', 'nrp', 'entry_year', 'department_code'],
  'AUTH-09': ['full_name', 'nrp', 'graduation_year', 'department_code'],
  'AUTH-10': ['email', 'password', 'confirm_password'],
  'ACC-03': ['full_name', 'phone', 'city', 'bio', 'skills'],
  'ACC-04': [
    'department_code',
    'graduation_year',
    'job_title',
    'company',
    'linkedin_url',
  ],
  'ACC-05': [
    'department_code',
    'nrp',
    'entry_year',
    'interests',
    'linkedin_url',
  ],
  'ACC-11': ['current_password', 'password', 'confirm_password'],
  'DIR-01': ['keyword'],
  'DIR-03': ['keyword'],
  'DIR-04': ['keyword'],
  'DIR-05': ['keyword'],
  'DIR-06': ['keyword'],
  'DIR-09': ['keyword'],
  'DIR-11': ['keyword'],
  'DIR-07': ['year', 'company', 'job_title'],
  'DIR-08': ['year', 'company', 'job_title'],
  'PRT-03': [
    'title',
    'category',
    'started_on',
    'finished_on',
    'project_role',
    'description',
    'project_url',
    'team',
    'tools',
    'technologies',
    'category_other',
  ],
  'PRT-04': [
    'title',
    'category',
    'started_on',
    'finished_on',
    'project_role',
    'description',
    'project_url',
    'team',
    'tools',
    'technologies',
    'category_other',
  ],
  'MEN-01': ['keyword'],
  'MEN-02': ['goals', 'topic', 'preparation', 'slot_id', 'availability_notes'],
  'JOB-01': ['keyword'],
  'JOB-03': ['portfolio_url', 'motivation'],
  'JOB-07': [
    'company',
    'title',
    'location',
    'employment_type',
    'description',
    'responsibilities',
    'qualifications',
    'closes_at',
  ],
  'IKS-01': ['keyword'],
  'IKS-03': [
    'title',
    'category',
    'starts_at',
    'time',
    'location',
    'description',
    'link',
  ],
};

const settingFields = <String, List<String>>{
  'ACC-09': ['show_in_directory', 'show_cv', 'allow_community_messages'],
  'ACC-10': [
    'notify_connections',
    'notify_mentoring',
    'notify_career',
    'notify_email',
  ],
};

const statuses = {
  'pending': 'Menunggu',
  'accepted': 'Diterima',
  'rejected': 'Ditolak',
  'cancelled': 'Dibatalkan',
  'completed': 'Selesai',
  'in_review': 'Ditinjau',
  'approved': 'Direferensikan',
};
