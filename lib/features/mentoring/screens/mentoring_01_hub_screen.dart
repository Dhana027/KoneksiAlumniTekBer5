import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/bottom_navigation.dart';
import '../../../core/widgets/koneksi_app_bar.dart';
import '../data/mentoring_repository.dart';
import '../models/mentor.dart';
import '../widgets/mentoring_widgets.dart';

/// MEN-01 — Mentoring Hub (Daftar Mentor).
/// Figma node: 2481:10881.
class Mentoring01HubScreen extends StatefulWidget {
  const Mentoring01HubScreen({super.key, this.repository});

  static const String screenCode = 'MEN-01';
  static const String figmaNodeId = '2481:10881';

  final MentoringRepository? repository;

  @override
  State<Mentoring01HubScreen> createState() => _Mentoring01HubScreenState();
}

class _Mentoring01HubScreenState extends State<Mentoring01HubScreen> {
  late final MentoringRepository _repository;
  final _searchController = TextEditingController();

  List<Mentor> _mentors = const [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _accountType;
  String _query = '';
  String? _selectedTopic;

  /// Hanya alumni yang tidak bisa mengajukan (RPC juga mengecek role).
  bool get _canRequest => _accountType != 'alumni';

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? MentoringRepository();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final results = await Future.wait([
        _repository.fetchMentors(),
        _repository.fetchMyAccountType(),
      ]);
      if (!mounted) return;
      setState(() {
        _mentors = results[0] as List<Mentor>;
        _accountType = results[1] as String?;
        _isLoading = false;
      });
    } on MentoringException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    }
  }

  List<String> get _allTopics {
    final topics = <String>{};
    for (final m in _mentors) {
      topics.addAll(m.topics);
    }
    return topics.toList()..sort();
  }

  List<Mentor> get _filteredMentors {
    final q = _query.trim().toLowerCase();
    return _mentors.where((m) {
      final matchTopic =
          _selectedTopic == null || m.topics.contains(_selectedTopic);
      if (!matchTopic) return false;
      if (q.isEmpty) return true;
      final haystack = [
        m.fullName,
        m.jobTitle ?? '',
        m.company ?? '',
        m.headline,
        ...m.topics,
        ...m.skills,
      ].join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList();
  }

  void _openForm(Mentor mentor) {
    Navigator.of(context).pushNamed(MentoringRoutes.form, arguments: mentor);
  }

  void _openMyRequests() {
    Navigator.of(context).pushNamed(MentoringRoutes.myRequests);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: KoneksiAppBar(
        onNotificationTap: () =>
            Navigator.of(context).pushNamed('/home_notifications/home_02'),
        onProfileTap: () => Navigator.of(context).pushNamed('/account/acc_01'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(child: _buildHeader()),
            ),
            ..._buildBody(),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
      bottomNavigationBar: KoneksiBottomNavigation(
        selectedIndex: 3,
        onDestinationSelected: (i) => navigateFromMentoringTab(context, i),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Mentoring Hub',
                style: GoogleFonts.workSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(
              height: 36,
              child: OutlinedButton.icon(
                onPressed: _openMyRequests,
                icon: const Icon(Icons.assignment_outlined, size: 18),
                label: const Text('Pengajuan Saya'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  textStyle: GoogleFonts.workSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Belajar langsung dari alumni SI ITS lewat sesi 1-on-1.',
          style: GoogleFonts.workSans(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _query = v),
          style: GoogleFonts.workSans(fontSize: 14),
          decoration:
              mentoringInputDecoration('Cari nama, perusahaan, atau topik...')
                  .copyWith(
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
        ),
        if (_allTopics.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _topicFilter('Semua', null),
                for (final t in _allTopics) _topicFilter(t, t),
              ],
            ),
          ),
        ],
        if (_accountType == 'alumni') ...[
          const SizedBox(height: 12),
          _buildNotice(
            'Kamu login sebagai alumni. Pengajuan mentoring hanya bisa dibuat '
            'oleh mahasiswa; pengajuan yang masuk ke kamu ada di "Pengajuan Saya".',
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _topicFilter(String label, String? value) {
    final active = _selectedTopic == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => setState(() => _selectedTopic = value),
        showCheckmark: false,
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.surface,
        side: BorderSide(color: active ? AppColors.primary : AppColors.border),
        labelStyle: GoogleFonts.workSans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: active ? Colors.white : AppColors.textTertiary,
        ),
        shape: const StadiumBorder(),
      ),
    );
  }

  Widget _buildNotice(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.infoBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.workSans(
                fontSize: 12.5,
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBody() {
    if (_isLoading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (_errorMessage != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: MentoringMessage(
            icon: Icons.cloud_off_outlined,
            title: 'Gagal memuat mentor',
            message: _errorMessage!,
            actionLabel: 'Coba lagi',
            onAction: _load,
          ),
        ),
      ];
    }
    final mentors = _filteredMentors;
    if (mentors.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: MentoringMessage(
            icon: Icons.person_search_outlined,
            title: _mentors.isEmpty
                ? 'Belum ada mentor tersedia'
                : 'Mentor tidak ditemukan',
            message: _mentors.isEmpty
                ? 'Alumni yang membuka sesi mentoring akan muncul di sini.'
                : 'Coba kata kunci atau topik lain.',
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.separated(
          itemCount: mentors.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _MentorCard(
            mentor: mentors[i],
            canRequest: _canRequest,
            onRequest: () => _openForm(mentors[i]),
          ),
        ),
      ),
    ];
  }
}

class _MentorCard extends StatelessWidget {
  const _MentorCard({
    required this.mentor,
    required this.canRequest,
    required this.onRequest,
  });

  final Mentor mentor;
  final bool canRequest;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MentorAvatar(initials: mentor.initials),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mentor.fullName,
                      style: GoogleFonts.workSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mentor.roleLine,
                      style: GoogleFonts.workSans(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (mentor.headline.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              mentor.headline,
              style: GoogleFonts.workSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textTertiary,
              ),
            ),
          ],
          if (mentor.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              mentor.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.workSans(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (mentor.topics.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in mentor.topics.take(4)) TopicChip(label: t),
                if (mentor.topics.length > 4)
                  TopicChip(label: '+${mentor.topics.length - 4}'),
              ],
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton(
              onPressed: canRequest ? onRequest : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
              ),
              child: const Text('Ajukan Mentoring'),
            ),
          ),
        ],
      ),
    );
  }
}
