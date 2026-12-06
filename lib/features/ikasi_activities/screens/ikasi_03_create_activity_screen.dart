import 'package:flutter/material.dart';
import 'package:fp_tekber_kel5/core/services/supabase_service.dart';
import 'package:fp_tekber_kel5/core/theme/app_colors.dart';
import 'package:fp_tekber_kel5/core/widgets/error_state.dart';
import 'package:fp_tekber_kel5/core/widgets/labeled_field.dart';
import 'package:fp_tekber_kel5/core/widgets/loading_state.dart';
import 'package:fp_tekber_kel5/core/widgets/primary_button.dart';
import 'package:fp_tekber_kel5/features/ikasi_activities/data/ikasi_repository.dart';

class Ikasi03CreateActivityScreen extends StatefulWidget {
  const Ikasi03CreateActivityScreen({super.key});

  static const String screenCode = 'IKS-03';
  static const String figmaNodeId = '2481:12956';

  @override
  State<Ikasi03CreateActivityScreen> createState() =>
      _Ikasi03CreateActivityScreenState();
}

class _Ikasi03CreateActivityScreenState
    extends State<Ikasi03CreateActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _registrationUrlCtrl = TextEditingController();

  late final IkasiRepository _repo;
  late Future<bool> _permissionFuture;

  String _category = 'seminar';
  String _status = 'published';
  DateTime? _startsAt;
  DateTime? _endsAt;
  bool _saving = false;

  final List<_LinkDraft> _links = [];

  @override
  void initState() {
    super.initState();
    _repo = IkasiRepository(SupabaseService.client);
    _permissionFuture = _loadPermission();
  }

  Future<bool> _loadPermission() async {
    final summary = await _repo.getMyAccountSummary();
    final permissions = Map<String, dynamic>.from(
      (summary['permissions'] as Map?) ?? {},
    );
    return permissions['can_publish_activities'] == true ||
        permissions['is_admin'] == true;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _locationCtrl.dispose();
    _registrationUrlCtrl.dispose();
    for (final l in _links) {
      l.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final initial = (isStart ? _startsAt : _endsAt) ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final value = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _startsAt = value;
        if (_endsAt != null && _endsAt!.isBefore(_startsAt!)) {
          _endsAt = _startsAt;
        }
      } else {
        _endsAt = value;
      }
    });
  }

  void _addLink() {
    setState(() => _links.add(_LinkDraft()));
  }

  void _removeLink(int index) {
    setState(() {
      final removed = _links.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    if (_startsAt != null && _endsAt != null && _endsAt!.isBefore(_startsAt!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Waktu selesai tidak boleh sebelum waktu mulai.'),
        ),
      );
      return;
    }

    final linkDrafts = <_LinkDraft>[];
    for (var i = 0; i < _links.length; i++) {
      final l = _links[i];
      final title = l.titleCtrl.text.trim();
      final url = l.urlCtrl.text.trim();
      if (title.isEmpty && url.isEmpty) continue;
      if (title.isEmpty || url.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tautan #${i + 1}: judul dan URL harus diisi.'),
          ),
        );
        return;
      }
      if (!_isHttpUrl(url)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Tautan #${i + 1}: URL harus diawali http:// atau https://',
            ),
          ),
        );
        return;
      }
      linkDrafts.add(l);
    }

    final regUrl = _registrationUrlCtrl.text.trim();
    if (regUrl.isNotEmpty && !_isHttpUrl(regUrl)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('URL pendaftaran harus diawali http:// atau https://'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final activity = await _repo.createActivity(
        title: _titleCtrl.text.trim(),
        description: _descriptionCtrl.text.trim().isEmpty
            ? null
            : _descriptionCtrl.text.trim(),
        category: _category,
        status: _status,
        locationName: _locationCtrl.text.trim().isEmpty
            ? null
            : _locationCtrl.text.trim(),
        startsAt: _startsAt,
        endsAt: _endsAt,
        registrationUrl: regUrl.isEmpty ? null : regUrl,
      );

      for (var i = 0; i < linkDrafts.length; i++) {
        final l = linkDrafts[i];
        await _repo.addActivityLink(
          activityId: activity.id,
          title: l.titleCtrl.text.trim(),
          url: l.urlCtrl.text.trim(),
          position: i + 1,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kegiatan berhasil dibuat.')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal membuat kegiatan: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  static bool _isHttpUrl(String value) {
    final lower = value.toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Kegiatan IKASI')),
      body: FutureBuilder<bool>(
        future: _permissionFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingState(message: 'Memeriksa izin...');
          }
          if (snapshot.hasError) {
            return ErrorState(
              message: 'Gagal memeriksa izin.\n${snapshot.error}',
              onRetry: () {
                setState(() => _permissionFuture = _loadPermission());
              },
            );
          }
          final canManage = snapshot.data ?? false;
          if (!canManage) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Anda tidak memiliki izin untuk memublikasikan kegiatan. Hubungi admin jika Anda seharusnya menjadi kontributor kegiatan.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                LabeledField(
                  label: 'Judul kegiatan *',
                  controller: _titleCtrl,
                  hintText: 'Contoh: Seminar Karier Alumni SI',
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Judul wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: 'Deskripsi',
                  controller: _descriptionCtrl,
                  hintText: 'Jelaskan tujuan, agenda, dan informasi penting kegiatan.',
                  maxLines: 4,
                ),
                const SizedBox(height: 12),
                _DropdownField(
                  label: 'Kategori *',
                  value: _category,
                  items: const [
                    DropdownMenuItem(value: 'seminar', child: Text('Seminar')),
                    DropdownMenuItem(
                      value: 'workshop',
                      child: Text('Workshop'),
                    ),
                    DropdownMenuItem(value: 'career', child: Text('Career')),
                  ],
                  onChanged: (v) => setState(() => _category = v ?? 'seminar'),
                ),
                const SizedBox(height: 12),
                _DropdownField(
                  label: 'Status *',
                  value: _status,
                  items: const [
                    DropdownMenuItem(
                      value: 'published',
                      child: Text('Published'),
                    ),
                    DropdownMenuItem(value: 'draft', child: Text('Draft')),
                    DropdownMenuItem(
                      value: 'cancelled',
                      child: Text('Cancelled'),
                    ),
                  ],
                  onChanged: (v) => setState(() => _status = v ?? 'published'),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: 'Lokasi',
                  controller: _locationCtrl,
                  hintText: 'Contoh: Aula Gedung SI / Online (Zoom)',
                ),
                const SizedBox(height: 12),
                _DateTimePickerField(
                  label: 'Waktu mulai',
                  value: _startsAt,
                  onPick: () => _pickDateTime(isStart: true),
                  onClear: _startsAt == null
                      ? null
                      : () => setState(() => _startsAt = null),
                ),
                const SizedBox(height: 12),
                _DateTimePickerField(
                  label: 'Waktu selesai',
                  value: _endsAt,
                  onPick: () => _pickDateTime(isStart: false),
                  onClear: _endsAt == null
                      ? null
                      : () => setState(() => _endsAt = null),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: 'URL pendaftaran (opsional)',
                  controller: _registrationUrlCtrl,
                  hintText: 'https://...',
                  keyboardType: TextInputType.url,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Tautan terkait',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _addLink,
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah'),
                    ),
                  ],
                ),
                if (_links.isEmpty)
                  const Text(
                    'Belum ada tautan. Tambahkan bila diperlukan.',
                    style: TextStyle(color: AppColors.textSecondary),
                  )
                else
                  ..._links.asMap().entries.map((entry) {
                    final i = entry.key;
                    final link = entry.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(12),
                        color: AppColors.surface,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Tautan ${i + 1}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => _removeLink(i),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                tooltip: 'Hapus tautan',
                              ),
                            ],
                          ),
                          TextField(
                            controller: link.titleCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Judul tautan',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: link.urlCtrl,
                            decoration: const InputDecoration(
                              labelText: 'URL (https://...)',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.url,
                          ),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text(
                    'Catatan: upload foto kegiatan (bucket activity-photos, maks. 5MB, JPG/PNG, posisi 1-5) dapat ditambahkan setelah integrasi file picker. Form ini sudah menyiapkan data kegiatan dan tautan sesuai schema.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Simpan Kegiatan',
                  isLoading: _saving,
                  onPressed: _saving ? null : _submit,
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LinkDraft {
  final TextEditingController titleCtrl = TextEditingController();
  final TextEditingController urlCtrl = TextEditingController();
  void dispose() {
    titleCtrl.dispose();
    urlCtrl.dispose();
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          items: items,
          onChanged: onChanged,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
      ],
    );
  }
}

class _DateTimePickerField extends StatelessWidget {
  const _DateTimePickerField({
    required this.label,
    required this.value,
    required this.onPick,
    this.onClear,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onPick;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final text = value == null ? 'Pilih tanggal & waktu' : _fmt(value!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onPick,
          borderRadius: BorderRadius.circular(8),
          child: InputDecorator(
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              suffixIcon: value == null
                  ? const Icon(Icons.calendar_today_outlined)
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: onClear,
                    ),
            ),
            child: Text(
              text,
              style: TextStyle(
                color: value == null
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _fmt(DateTime dt) {
    final local = dt.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final m = (local.month >= 1 && local.month <= 12)
        ? months[local.month - 1]
        : '${local.month}';
    return '${local.day} $m ${local.year}, ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}
