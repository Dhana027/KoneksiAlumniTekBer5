// ignore_for_file: deprecated_member_use
// Material remains compatible with the Flutter version used by the project.
import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/services/progress_repository.dart';
import '../../core/documents/attachment_viewer.dart';
import '../../core/documents/attachment_data.dart';
import '../../core/figma/design_canvas.dart';
import '../../core/figma/design_node.dart';
import '../../core/figma/media_gallery.dart';
import 'app_state.dart';
import 'data_binding.dart';
import 'form_bindings.dart';

import '../app_router.dart';
import 'feature_screen.dart';
// Mentoring: logic tiap layar ada di file screen masing-masing.
import '../../features/mentoring/screens/mentoring_01_hub_screen.dart'
    show MentoringHubActions;
import '../../features/mentoring/screens/mentoring_02_form_pengajuan_screen.dart'
    show FormPengajuanMentoringActions, mentoringUsulanSlot;
import '../../features/mentoring/screens/mentoring_03_konfirmasi_pengajuan_screen.dart'
    show KonfirmasiPengajuanMentoringActions;
import '../../features/mentoring/screens/mentoring_05_status_mentoring_screen.dart'
    show StatusMentoringActions;

part '../../features/authentication/logic/figma_authentication_actions.dart';
part '../../features/account/logic/figma_account_actions.dart';
part '../../features/directory/logic/figma_directory_actions.dart';
part '../../features/portfolio/logic/figma_portfolio_actions.dart';
part '../../features/job_referral/logic/figma_job_referral_actions.dart';
part '../../features/home_notifications/logic/figma_home_notifications_actions.dart';
part '../../features/ikasi_activities/logic/figma_ikasi_activities_actions.dart';

class FigmaApp extends StatefulWidget {
  final AppState state;
  const FigmaApp({super.key, required this.state});
  @override
  State<FigmaApp> createState() => _FigmaAppState();
}

class _FigmaAppState extends FigmaActionHost
    with
        AuthenticationActions,
        AccountActions,
        DirectoryActions,
        PortfolioActions,
        MentoringHubActions,
        FormPengajuanMentoringActions,
        KonfirmasiPengajuanMentoringActions,
        StatusMentoringActions,
        JobReferralActions,
        HomeActions,
        ActivityActions {
  Timer? splash;
  StreamSubscription<AuthState>? auth;
  AuthState? _pendingAuth;
  Object? _pendingAuthError;
  bool _authScheduled = false;
  @override
  void initState() {
    super.initState();
    s.addListener(_resumeAuth);
    auth = s.repo.client?.auth.onAuthStateChange.listen(
      (event) {
        _pendingAuth = event;
        _pendingAuthError = null;
        _resumeAuth();
      },
      onError: (Object error, StackTrace stack) {
        _pendingAuthError = error;
        _pendingAuth = null;
        _resumeAuth();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Terima callback awal SDK sebelum menentukan halaman pertama.
      await Future<void>.delayed(Duration.zero);
      if (!mounted) return;
      try {
        s.recovery =
            s.recovery ||
            _pendingAuth?.event == AuthChangeEvent.passwordRecovery;
        if (_pendingAuthError == null) await s.initialize();
      } catch (e) {
        if (mounted) {
          s.error = AppState.readableError(e);
          s.update();
        }
      }
      _resumeAuth();
    });
    if (s.screen == 'AUTH-01') {
      splash = Timer(const Duration(seconds: 6), () {
        if (s.screen == 'AUTH-01' && !s.recovery) {
          s.go(s.repo.signedIn ? 'HOME-01' : 'AUTH-02', replace: true);
        }
      });
    }
  }

  void _resumeAuth() {
    if (!mounted ||
        s.busy ||
        _authScheduled ||
        (_pendingAuth == null && _pendingAuthError == null)) {
      return;
    }
    _authScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _authScheduled = false;
      if (!mounted || s.busy) return;
      final event = _pendingAuth;
      final error = _pendingAuthError;
      _pendingAuth = null;
      _pendingAuthError = null;
      if (error != null) {
        if (!s.repo.signedIn) await s.go('AUTH-11', root: true);
        if (!mounted) return;
        s.error = AppState.readableError(error);
        s.update();
        return;
      }
      if (event?.event == AuthChangeEvent.passwordRecovery) {
        s.recovery = true;
        await recoverPassword();
      } else if (event?.event == AuthChangeEvent.signedOut) {
        s.clearSession();
        await s.go('AUTH-03', root: true);
      } else if (event?.session != null &&
          s.repo.signedIn &&
          s.screen.startsWith('AUTH-') &&
          !s.recovery) {
        await run(() => s.go('HOME-01', root: true));
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void dispose() {
    s.removeListener(_resumeAuth);
    splash?.cancel();
    auth?.cancel();
    super.dispose();
  }

  @override
  void toast(String text) {
    messenger.currentState?.showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 110),
      ),
    );
  }

  @override
  BuildContext get ui => navigator.currentContext!;
  @override
  Future<void> run(Future<void> Function() task) async {
    if (s.busy) return;
    s.busy = true;
    s.error = null;
    s.update();
    try {
      await task();
    } catch (e) {
      if (mounted) {
        s.error = AppState.readableError(e);
        toast(s.error!);
      }
    } finally {
      s.busy = false;
      if (mounted) s.update();
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: navigator,
    scaffoldMessengerKey: messenger,
    debugShowCheckedModeBanner: false,
    title: 'KonekSI Alumni',
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'WorkSans',
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff006481)),
      scaffoldBackgroundColor: const Color(0xffedf1f4),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    ),
    routes: AppRouter.routes,
    builder: (context, child) =>
        FigmaScope(state: s, onAction: action, onPick: pick, child: child!),
    home: AnimatedBuilder(
      animation: s,
      builder: (context, _) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) s.back();
        },
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: DesignCanvas(state: s, onAction: action, onPick: pick),
                ),
                if (s.busy)
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
                if (s.error != null &&
                    s.screen != 'DIR-12' &&
                    s.screen != 'AUTH-04')
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 106,
                    child: Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(8),
                      color: const Color(0xffffdad6),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                s.error!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xffba1a1a),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Muat ulang',
                              onPressed: () => s.loadScreen(),
                              icon: const Icon(Icons.refresh, size: 18),
                            ),
                            IconButton(
                              tooltip: 'Tutup pesan',
                              onPressed: () {
                                s.error = null;
                                s.update();
                              },
                              icon: const Icon(Icons.close, size: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  @override
  List<DesignNode> ancestors(String id) {
    List<DesignNode>? visit(DesignNode n) {
      if (n.id == id) return [n];
      for (final c in n.children) {
        final p = visit(c);
        if (p != null) return [n, ...p];
      }
      return null;
    }

    return visit(s.view) ?? [];
  }

  @override
  Future<void> action(DesignNode n) async {
    try {
      await dispatch(n);
    } catch (e) {
      s.error = AppState.readableError(e);
      toast(s.error!);
      s.update();
    }
  }

  Future<void> dispatch(DesignNode n) async {
    if (s.busy || n.values['disabled'] == true) return;
    final label = n.plainText.trim().replaceAll(RegExp(r'\s+'), ' ');
    final path = ancestors(n.id);
    if (n.values['action'] == 'preview-bio') {
      final person = s.screen == 'ACC-02' ? s.me : s.selected['person'];
      if (person == null) return;
      await run(() async {
        final name = str(person['full_name'], 'KonekSI').replaceAll(' ', '_');
        final sample = person['_biography'] as String?;
        final file = sample == null
            ? Attachment('Biografi_$name.png', await profilePng(person))
            : await samplePdf(sample, 'Biografi_$name.pdf');
        await showAttachment(file);
      });
      return;
    }
    if (n.values['action'] == 'cv-link' || n.values['action'] == 'file-link') {
      await run(() async {
        final path = n.values['storagePath'];
        if (path == null) throw StateError('Dokumen belum tersedia.');
        await showAttachment(
          await s.repo.storedAttachment(
            n.values['bucket'] ?? 'cv-documents',
            path,
            n.values['fileName'],
          ),
        );
      });
      return;
    }
    if (n.values['action'] == 'sample-project-brief') {
      final project = s.selected['portfolio'];
      final base = project?['_brief'] as String?;
      if (base == null) return;
      await run(() async {
        final name = str(project?['title']).replaceAll(' ', '_');
        await showAttachment(await samplePdf(base, 'Proyek_$name.pdf'));
      });
      return;
    }
    if (n.values['action'] == 'own-cv') {
      await openCv();
      return;
    }
    if (n.values['action'] == 'gallery') {
      await showGallery(n);
      return;
    }
    if (n.values['action'] == 'link') {
      await openLink(n.values['url']);
      return;
    }
    // Daftar Portofolio: ikon (+) langsung membuka form Tambah Portofolio.
    if (s.screen == 'PRT-01' &&
        n.name == 'div.iconbtn' &&
        n.baseId == '2481:10207') {
      await openCreatePortfolio();
      return;
    }
    // Detail Portofolio: pensil -> Edit, sampah -> Konfirmasi Hapus.
    // Keduanya memakai portofolio yang sedang dibuka (s.selected['portfolio']).
    if (s.screen == 'PRT-02' &&
        n.name == 'div.iconbtn' &&
        path.any((x) => x.name == 'div.acts')) {
      await openPortfolioAction(n.baseId == '2481:10360' ? 'PRT-05' : 'PRT-04');
      return;
    }
    if (s.screen == 'HOME-02') {
      if (label.startsWith('Belum dibaca') || label == 'Semua') {
        await s.chooseCategory(label == 'Semua' ? label : 'Belum dibaca');
        return;
      }
      if (label == 'Muat notifikasi lainnya') {
        await s.moreNotifications();
        return;
      }
      if (label == 'Terima' || label == 'Tolak') {
        selectCard(n, 'notification');
        await respond(label == 'Terima');
        return;
      }
    }
    if (s.screen == 'IKS-01' &&
        path.any((x) => x.baseId == '2481:12650') &&
        n.name == 'div.btn') {
      await activityFilter();
      return;
    }
    if (s.screen == 'MEN-02' && n.values['slotId'] != null) {
      await pilihJadwalMentoring(n.values['slotId']);
      return;
    }
    if (s.screen == 'MEN-05' &&
        // Perubahan 15 Des: + "Batalkan sesi" untuk mentor.
        [
          'Terima',
          'Tolak',
          'Selesaikan',
          'Atur pertemuan',
          'Batalkan sesi',
        ].contains(label)) {
      await manageMentoring(label);
      return;
    }
    if (s.screen == 'JOB-06' &&
        ['Tinjau', 'Referensikan', 'Tolak'].contains(label)) {
      await manageReferral(label);
      return;
    }
    if (s.screen == 'HOME-01' && label == 'Lihat semua') {
      await s.go('JOB-01');
      return;
    }
    if (path.any((x) => x.name == 'div.bnav')) {
      final nav = path
          .firstWhere(
            (x) =>
                x.text != null &&
                [
                  'Beranda',
                  'Direktori',
                  'Job Referral',
                  'Mentoring',
                  'IKASI',
                ].contains(x.text),
            orElse: () => n,
          )
          .plainText;
      final text = nav.isEmpty
          ? path
                .where((x) => x.name == 'div')
                .map((x) => x.plainText)
                .where(
                  (x) => [
                    'Beranda',
                    'Direktori',
                    'Job Referral',
                    'Mentoring',
                    'IKASI',
                  ].contains(x),
                )
                .firstOrNull
          : nav;
      final route = {
        'Beranda': 'HOME-01',
        'Direktori': 'DIR-01',
        'Job Referral': 'JOB-01',
        'Mentoring': 'MEN-01',
        'IKASI': 'IKS-01',
      }[text];
      if (route != null) {
        await s.go(route, root: true);
        return;
      }
    }
    if (n.name == 'div.sheet-bg') {
      await s.back();
      return;
    }

    // Di prototype Figma, tombol kembali ACC-10 mengarah ke ACC-09.
    // Jangan memakai s.back() untuk kasus ini karena AppState dapat
    // mengarahkan seluruh detail akun kembali ke ACC-01.
    if (s.screen == 'ACC-10' &&
        path.any((x) => x.name == 'div.back') &&
        (n.name == 'div.back' || n.name == 'div.iconbtn')) {
      await s.go('ACC-09', root: true);
      return;
    }
    if (path.any((x) => x.name == 'div.back') &&
        (n.name == 'div.back' || n.name == 'div.iconbtn')) {
      if (['PRT-03', 'PRT-04'].contains(s.screen)) clearPortfolioDraft();
      await s.back();
      return;
    }
    if (n.name == 'div.iconbtn' && path.any((x) => x.name == 'div.acts')) {
      await s.go(n.x < 20 ? 'HOME-02' : 'ACC-01');
      return;
    }
    if (n.name == 'div.upload' ||
        path.any((x) => x.name == 'div.upload') ||
        label == 'Pilih file' ||
        label == 'Ganti' ||
        label == 'Ubah foto' ||
        label.contains('Ganti file')) {
      await upload(n);
      return;
    }
    if (label.endsWith('akun? Daftar') ||
        label == 'Gabung' ||
        label == 'Daftar Akun Baru' ||
        label == 'Daftar' ||
        label == 'Buat akun') {
      await s.go('AUTH-07');
      return;
    }
    if (label.endsWith('akun? Masuk') ||
        label == 'Masuk Portal' ||
        label == 'Mulai Eksplorasi Sekarang' ||
        label == 'Kembali ke Masuk') {
      if (s.screen == 'AUTH-11') {
        s.forms['AUTH-03'] = {'email': s.verificationEmail};
        s.forms.remove('AUTH-10');
      }
      await s.go('AUTH-03', root: label == 'Kembali ke Masuk');
      return;
    }
    if (label == 'Lupa kata sandi?' || label == 'Lupa kata sandi') {
      await s.go('AUTH-05');
      return;
    }
    if (s.screen == 'AUTH-07' &&
        ['2481:6140', '2481:6153'].contains(n.baseId)) {
      s.role = n.baseId == '2481:6153' ? 'alumni' : 'mahasiswa';
      s.update();
      return;
    }
    if (s.screen.startsWith('AUTH-')) {
      await authAction(label);
      return;
    }
    if (label == 'Batal') {
      final bucket = s.screen.startsWith('PRT-')
          ? 'portfolio-files'
          : s.screen == 'IKS-03'
          ? 'activity-photos'
          : null;
      if (bucket != null) {
        pendingFiles.remove(bucket);
        s.draftUploads.remove(bucket);
      }
      if ([
        'PRT-03',
        'PRT-04',
        'IKS-03',
        'MEN-02',
        'JOB-03',
      ].contains(s.screen)) {
        s.forms.remove(s.screen);
      }
    }
    if (label == 'Batal' ||
        label == 'Tetap masuk' ||
        label == 'Kembali' ||
        label == 'Selesai melihat') {
      await s.back();
      return;
    }
    final menus = {
      'Informasi pribadi': 'ACC-02',
      'Edit informasi pribadi': 'ACC-03',
      'Pendidikan & karier': s.me['account_type'] == 'mahasiswa'
          ? 'ACC-05'
          : 'ACC-04',
      'Portofolio': 'PRT-01',
      'CV & dokumen': (s.data['cv_documents'] ?? []).isEmpty
          ? 'ACC-06'
          : 'ACC-07',
      'Privasi & notifikasi': 'ACC-09',
      // Alias untuk tetap mendukung label lama yang mungkin masih ada di cache.
      'Privasi akun': 'ACC-09',
      'Preferensi notifikasi': 'ACC-10',
      'Notifikasi': 'ACC-10',
      'Ubah kata sandi': 'ACC-11',
      'Keluar': 'ACC-12',
      'Lengkapi sekarang': 'ACC-03',
    };
    if (s.screen == 'ACC-07') {
      if (label.startsWith('Ganti CV')) {
        await upload(n);
        return;
      }
      if (label.startsWith('Lihat dokumen')) {
        await openCv();
        return;
      }
      if (label.startsWith('Hapus CV')) {
        await deleteCv();
        return;
      }
    }
    if (s.screen.startsWith('ACC-')) {
      if (label == 'Keluar' && s.screen == 'ACC-12') {
        await run(() async {
          await s.repo.signOut();
          s.clearSession();
          pendingFiles.clear();
          await s.go('AUTH-03', root: true);
        });
        return;
      }
      for (final m in menus.entries) {
        if (label == m.key ||
            n.name == 'div.menu-item' && label.startsWith(m.key)) {
          if (m.key == 'Portofolio') s.selected.remove('portfolio_owner');
          await s.go(m.value);
          return;
        }
      }
      if (label.startsWith('Simpan')) {
        await saveAccount();
        return;
      }
      if (label.contains('Pratinjau') || label.contains('Lihat CV')) {
        await openCv();
        return;
      }
      if (label.toLowerCase().contains('hapus')) {
        await deleteCv();
        return;
      }
    }
    if ([
          'Explore Directory',
          'Direktori Alumni',
          'Talent Pool',
          'Mentoring',
          'Aktivitas IKASI',
          'Update Profile',
        ].contains(label) ||
        n.name == 'div.card' && s.screen == 'HOME-01' && n.recordId == null) {
      final route =
          label.startsWith('Direktori') || label == 'Explore Directory'
          ? 'DIR-03'
          : label.startsWith('Talent Pool')
          ? 'DIR-01'
          : label.startsWith('Mentoring')
          ? 'MEN-01'
          : label.startsWith('Aktivitas')
          ? 'IKS-01'
          : 'ACC-03';
      await s.go(route);
      return;
    }
    if (label == 'Talent Pool') {
      await s.go('DIR-01');
      return;
    }
    if (label == 'Direktori Alumni') {
      await s.go('DIR-03');
      return;
    }
    if (label == 'Pengajuan Saya') {
      await s.go(s.screen.startsWith('MEN-') ? 'MEN-04' : 'JOB-05');
      return;
    }
    if (label == 'Cari Mentor') {
      await s.go('MEN-01');
      return;
    }
    if (label == 'Lowongan') {
      await s.go('JOB-01');
      return;
    }
    if (s.screen.startsWith('DIR-')) {
      if (await directoryAction(n, label)) return;
    }
    if (s.screen.startsWith('DIR-') &&
        s.selected['person']?['_sample'] != null &&
        s.selected['person']?['_biography'] == null &&
        const ['Connect', 'Message', 'Kirim Pesan'].contains(label) &&
        !s.repo.demo) {
      toast('Profil contoh tidak menerima pesan atau koneksi.');
      return;
    }
    if (label == 'Connect') {
      await run(() async {
        final person = s.selected['person'];
        if (person == null) throw StateError('Pilih profil terlebih dahulu.');
        final sample = s.screen == 'DIR-10' && person['_biography'] != null;
        final connectionRepo = sample ? s.sampleInteractions : s.repo;
        final r = await connectionRepo.connect(person['id']);
        person['connection_status'] = r['status'];
        s.update();
        toast(
          sample
              ? 'Permintaan koneksi contoh dicatat.'
              : r['status'] == 'accepted'
              ? 'Sudah terhubung'
              : 'Permintaan koneksi dikirim.',
        );
      });
      return;
    }
    if (label == 'Message' ||
        label == 'Kirim Pesan' ||
        n.name == 'div.btn' && label.isEmpty && s.screen == 'DIR-01') {
      if (s.screen == 'DIR-01') selectCard(n, 'person');
      await chat();
      return;
    }
    if (label == 'Tambah portofolio' && s.screen == 'PRT-01') {
      await openCreatePortfolio();
      return;
    }
    if (s.screen.startsWith('PRT-')) {
      if (label == 'Simpan' || label == 'Simpan perubahan') {
        await savePortfolio();
        return;
      }
      if (label == 'Hapus portofolio' && s.screen == 'PRT-05') {
        await deleteSelectedPortfolio();
        return;
      }
      if (label.contains('figma.com') || label == 'Tautan proyek') {
        await openLink(s.selected['portfolio']?['project_url']);
        return;
      }
    }
    if (label == 'Ajukan Sesi') {
      // Perubahan 15 Des: alumni tidak bisa mengajukan sesi (aturan RPC).
      if (!await canRequestMentoring()) return;
      selectCard(n, 'mentor');
      await s.go('MEN-02');
      return;
    }
    if (label == 'Daftar jadi Mentor') {
      await mentorRegistration();
      return;
    }
    if (s.screen == 'MEN-02' && label == 'Kirim Pengajuan') {
      await submitMentoring();
      return;
    }
    if (s.screen == 'MEN-03') {
      await navigasiKonfirmasiMentoring(label);
      return;
    }
    if (s.screen == 'MEN-05' && label == 'Batalkan') {
      await cancelRequest('mentoring');
      return;
    }
    if (label == 'Gabung Sesi' && await gabungSesiMentoring()) return;
    if (label == 'Post') {
      if (!s.repo.demo && s.me['account_type'] != 'alumni') {
        toast('Hanya alumni yang dapat memublikasikan lowongan.');
        return;
      }
      await s.go('JOB-07');
      return;
    }
    if (label == 'Request Referral' ||
        label == 'Ajukan Referral' ||
        label == 'Apply') {
      if (s.screen != 'JOB-02') selectCard(n, 'job');
      final job = s.selected['job'];
      if (job == null) {
        toast('Pilih lowongan terlebih dahulu.');
        return;
      }
      final deadline = DateTime.tryParse(job['closes_at']?.toString() ?? '');
      if (job['status'] != 'published' ||
          deadline != null && deadline.isBefore(DateTime.now())) {
        toast('Lowongan ini sudah tidak menerima pengajuan.');
        return;
      }
      if (job['allows_referral'] == false) {
        await openLink(job['application_url']);
        return;
      }
      await s.go('JOB-03');
      return;
    }
    if (s.screen == 'JOB-03' && label == 'Kirim Pengajuan') {
      await submitReferral();
      return;
    }
    if (label == 'Publish Lowongan') {
      await publishJob();
      return;
    }
    if (s.screen == 'JOB-04') {
      await s.go(
        label == 'Lihat Pengajuan Saya' ? 'JOB-05' : 'JOB-01',
        root: true,
      );
      return;
    }
    if (label == 'Lihat Lowongan') {
      final r = s.selected['referral'];
      s.selected['job'] = s.record('job', r?['job_id']) ?? {};
      await s.go('JOB-02');
      return;
    }
    if (label == 'Buat') {
      if (!s.repo.demo &&
          s.repo.accountSummary['permissions']?['can_publish_activities'] !=
              true) {
        toast('Akun ini belum memiliki izin memublikasikan kegiatan.');
        return;
      }
      await s.go('IKS-03');
      return;
    }
    if (label == 'Publikasikan') {
      await publishActivity();
      return;
    }
    if (label == 'Link Terkait' || label.startsWith('Link Terkait')) {
      final links = s.selected['activity']?['activity_links'] as List? ?? [];
      await openLink(links.isEmpty ? null : links.first['url']);
      return;
    }
    if (s.screen == 'HOME-02' && label == 'Tandai dibaca') {
      await run(() async {
        await s.repo.markRead();
        await s.refresh('notifications');
        s.changed('notifications');
      });
      return;
    }
    if (label == 'Terima' || label == 'Tolak' || label == 'Terima Permintaan') {
      await respond(label.startsWith('Terima'));
      return;
    }
    if (label == 'Detail' ||
        label == 'Lihat detail' ||
        n.name == 'div.card' ||
        n.values['recordId'] != null) {
      await openCard(n);
      return;
    }
    if (n.name == 'span.chip' ||
        label.startsWith('Semua') ||
        [
          'UI/UX',
          'Data',
          'Marketing',
          'Full-time',
          'Internship',
          'Remote',
          'Seminar',
          'Workshop',
          'Career',
          'Menunggu',
          'Diterima',
          'Selesai',
          'Ditinjau',
          'Direferensikan',
          'Proyek',
          'Desain',
        ].contains(label)) {
      await s.chooseCategory(label.startsWith('Semua') ? 'Semua' : label);
      s.dirty.addAll([
        'mentors',
        'jobs',
        'activities',
        'mentoring_requests',
        'referral_requests',
        'portfolios',
      ]);
      s.update();
      return;
    }
  }

  @override
  void selectCard(DesignNode node, String kind) {
    var row = s.record(kind, node.recordId);
    // Kartu portofolio selalu membawa ID-nya sendiri. Jika ID itu tidak
    // ditemukan, jangan diam-diam memilih portofolio lain berdasarkan urutan.
    if (row == null && kind == 'portfolio' && node.recordId != null) return;
    if (row == null) {
      final cfg = lists[s.screen];
      final path = ancestors(node.id);
      final index =
          cfg?.cards.indexWhere((id) => path.any((n) => n.baseId == id)) ?? -1;
      final list = kind == 'person'
          ? s.screen == 'DIR-01'
                ? (s.data['directory'] ?? [])
                      .where((r) => r['account_type'] == 'mahasiswa')
                      .toList()
                : (s.data['directory'] ?? [])
                      .where((r) => r['account_type'] == 'alumni')
                      .toList()
          : s.data[{
                  'mentor': 'mentors',
                  'job': 'jobs',
                  'portfolio': 'portfolios',
                  'activity': 'activities',
                  'mentoring': 'mentoring_requests',
                  'referral': 'referral_requests',
                  'notification': 'notifications',
                }[kind]] ??
                [];
      if (list.isNotEmpty) {
        row = list[(index < 0 ? 0 : index).clamp(0, list.length - 1)];
      }
    }
    if (row != null) s.selected[kind] = row;
  }

  @override
  Future<void> openCard(DesignNode n) async {
    final kind =
        n.values['recordKind'] as String? ??
        (s.screen.startsWith('DIR-')
            ? 'person'
            : s.screen.startsWith('PRT-')
            ? 'portfolio'
            : s.screen == 'MEN-04'
            ? 'mentoring'
            : s.screen == 'JOB-05'
            ? 'referral'
            : s.screen.startsWith('MEN-')
            ? 'mentor'
            : s.screen.startsWith('JOB-')
            ? 'job'
            : s.screen.startsWith('IKS-')
            ? 'activity'
            : 'notification');
    selectCard(n, kind);
    if (kind == 'notification') {
      await openNotification();
      return;
    }
    final next = {
      'person': s.selected['person']?['account_type'] == 'mahasiswa'
          ? 'DIR-02'
          : 'DIR-10',
      'portfolio': 'PRT-02',
      'mentoring': 'MEN-05',
      'referral': 'JOB-06',
      'mentor': 'MEN-02',
      'job': 'JOB-02',
      'activity': 'IKS-02',
      'notification': 'HOME-03',
    }[kind];
    final selectedPerson = s.selected['person'];
    if (kind == 'person' && selectedPerson?['_biography'] != null) {
      selectedPerson!['connection_status'] = (await s.sampleInteractions
          .connectionState(selectedPerson['id']))?['status'];
    }
    if (kind == 'person' &&
        !s.repo.demo &&
        selectedPerson != null &&
        selectedPerson['_sample'] == null) {
      final person = s.selected['person']!;
      person['connection_status'] = (await s.repo.connectionState(
        person['id'],
      ))?['status'];
      person['education'] = await s.repo.profileDetails(
        person['id'],
        'education_history',
      );
      person['experiences'] = await s.repo.profileDetails(
        person['id'],
        'experience_history',
      );
    }
    // Perubahan 15 Des: kartu mentor membuka form pengajuan, khusus mahasiswa.
    if (kind == 'mentor' && !await canRequestMentoring()) return;
    if (next != null) await s.go(next);
  }

  @override
  Future<void> pick(String key, DesignNode node) async {
    if (['started_on', 'finished_on', 'starts_at', 'closes_at'].contains(key)) {
      final d = await showDatePicker(
        context: ui,
        initialDate: DateTime.tryParse(s.value(key)) ?? DateTime.now(),
        firstDate: DateTime(1950),
        lastDate: DateTime(2100),
      );
      if (d != null) {
        s.field(key, d.toIso8601String().split('T').first);
        s.update();
      }
      return;
    }
    if (key == 'time') {
      if (!mounted) return;
      final t = await showTimePicker(context: ui, initialTime: TimeOfDay.now());
      if (t != null) {
        s.field(
          key,
          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
        );
        s.update();
      }
      return;
    }
    List<MapEntry<String, String>> options = [];
    if (key == 'department_code') {
      final rows = s.data['departments'] ?? await s.repo.load('departments');
      options = rows
          .map((r) => MapEntry(str(r['code']), str(r['name'])))
          .toList();
    } else if (key == 'employment_type') {
      options = {
        'full_time': 'Full-time',
        'part_time': 'Part-time',
        'contract': 'Kontrak',
        'internship': 'Magang',
        'freelance': 'Freelance',
      }.entries.toList();
    } else if (key == 'category') {
      options =
          (s.screen.startsWith('IKS-')
                  ? {
                      'seminar': 'Seminar',
                      'workshop': 'Workshop',
                      'career': 'Career',
                    }
                  : {for (final o in portfolioPickerOptions) o: o})
              .entries
              .toList();
    } else if (key == 'slot_id') {
      final mentor = s.selected['mentor'];
      if (mentor == null) {
        toast('Pilih mentor terlebih dahulu.');
        return;
      }
      try {
        final rows = await s.repo.slots(mentor['user_id'] ?? mentor['id']);
        s.data['mentor_slots'] = rows;
        options = rows
            .map(
              (r) => MapEntry(str(r['id']), date(r['starts_at'], time: true)),
            )
            .toList();
        // Perubahan 15 Des: mahasiswa juga bisa mengusulkan waktu sendiri.
        options.add(const MapEntry(mentoringUsulanSlot, 'Usulkan waktu lain…'));
      } catch (e) {
        toast(AppState.readableError(e));
        return;
      }
    } else {
      final field = key == 'year' ? 'entry_year' : key;
      options = s.membersOfType
          .map((r) => str(r[field], ''))
          .where((v) => v.isNotEmpty)
          .toSet()
          .map((v) => MapEntry(v, v))
          .toList();
      options.insert(0, const MapEntry('', 'Semua'));
    }
    if (options.isEmpty) {
      toast(
        key == 'slot_id'
            ? 'Mentor belum membuka jadwal.'
            : 'Belum ada pilihan tersedia.',
      );
      return;
    }
    if (!mounted) return;
    final choice = await showModalBottomSheet<String>(
      context: ui,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 480),
          child: ListView(
            shrinkWrap: true,
            children: options
                .map(
                  (o) => ListTile(
                    title: Text(o.value),
                    onTap: () => Navigator.pop(context, o.key),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
    // Perubahan 15 Des: pilihan "Usulkan waktu lain" membuka tanggal & jam.
    if (key == 'slot_id' && choice == mentoringUsulanSlot) {
      await proposeMentoringTime();
      return;
    }
    if (choice != null) {
      s.field(key, choice);
      if (key == 'category' &&
          s.screen.startsWith('PRT-') &&
          choice != 'Lainnya') {
        s.field('category_other', '');
      }
      s.update();
    }
  }

  @override
  Future<void> openLink(dynamic value) async {
    if (value == null || value.toString().trim().isEmpty) {
      toast('Tautan belum tersedia.');
      return;
    }
    final url = Uri.tryParse(normalizeUrl(value.toString()));
    if (url == null || !['https', 'http'].contains(url.scheme)) {
      toast('Tautan tidak valid.');
      return;
    }
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        toast('Tautan tidak dapat dibuka.');
      }
    } catch (_) {
      toast('Tautan tidak dapat dibuka.');
    }
  }

  @override
  Future<void> showGallery(DesignNode node) async {
    final images = (node.values['images'] as List? ?? []).cast<String>();
    if (images.isEmpty) {
      toast('Belum ada gambar.');
      return;
    }
    await showDialog(
      context: ui,
      builder: (_) => MediaViewer(
        images: images,
        initial: node.values['imageIndex'] as int? ?? 0,
        download: (index) async {
          final source = images[index];
          if (source.startsWith('assets/samples/')) {
            return Attachment(source.split('/').last, await assetBytes(source));
          }
          final isProject = s.screen.startsWith('PRT-');
          final parent = s.selected[isProject ? 'portfolio' : 'activity'];
          final files =
              parent?[isProject ? 'portfolio_files' : 'activity_photos']
                  as List? ??
              [];
          final file = files.where((f) => f['_url'] == source).firstOrNull;
          if (file == null) throw StateError('Gambar tidak tersedia.');
          return s.repo.storedAttachment(
            isProject ? 'portfolio-files' : 'activity-photos',
            file['storage_path'],
            file['file_name'],
          );
        },
      ),
    );
  }

  @override
  void require(String v, String error) {
    if (v.trim().isEmpty) throw StateError(error);
  }

  @override
  void validateEmail(String v) {
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())) {
      throw StateError('Masukkan alamat email yang valid.');
    }
  }

  @override
  void validatePassword(String v) {
    if (!meetsPasswordLength(v) || !meetsPasswordComposition(v)) {
      throw StateError('Gunakan minimal 8 karakter, berisi huruf dan angka.');
    }
  }

  @override
  int year(String v) {
    final n = int.tryParse(v);
    if (n == null || n < 1950 || n > 2100) {
      throw StateError('Tahun harus antara 1950 dan 2100.');
    }
    return n;
  }

  @override
  String normalizeUrl(String v) {
    final text = v.trim();
    return text.startsWith(RegExp(r'https?://')) ? text : 'https://$text';
  }

  @override
  String? emptyNull(String v) => v.trim().isEmpty ? null : v;
  @override
  List<String> lines(String v) =>
      v.split('\n').map((v) => v.trim()).where((v) => v.isNotEmpty).toList();
}

abstract class FigmaActionHost extends State<FigmaApp> {
  AppState get s => widget.state;
  final messenger = GlobalKey<ScaffoldMessengerState>();
  final navigator = GlobalKey<NavigatorState>();
  final pendingFiles = <String, List<PlatformFile>>{};
  String? uploadedCvName;
  BuildContext get ui => navigator.currentContext!;
  void toast(String text);
  Future<void> run(Future<void> Function() task);
  Future<void> authAction(String label);
  Future<void> recoverPassword();
  Future<void> saveAccount();
  Future<void> upload(DesignNode node);
  Future<List<JsonRow>> attachFiles(String bucket, String parent);
  Future<void> showAttachment(Attachment file) async {
    if (!mounted) return;
    messenger.currentState?.removeCurrentSnackBar();
    await navigator.currentState!.push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => AttachmentViewer(file: file),
      ),
    );
  }

  Future<void> openCv({String? userId});
  Future<void> deleteCv();
  Future<bool> directoryAction(DesignNode n, String label);
  Future<void> chat();
  Future<void> savePortfolio();
  Future<void> submitMentoring();
  Future<void> cancelRequest(String kind);
  Future<void> mentorRegistration();
  Future<void> createSlot();
  Future<void> submitReferral();
  Future<void> publishJob();
  Future<void> openNotification();
  Future<void> respond(bool accept);
  Future<void> publishActivity();
  Future<void> activityFilter();
  Future<void> manageMentoring(String action);
  Future<void> manageReferral(String action);
  Future<void> showGallery(DesignNode node);
  List<DesignNode> ancestors(String id);
  Future<void> action(DesignNode n);
  void selectCard(DesignNode node, String kind);
  Future<void> openCard(DesignNode n);
  Future<void> pick(String key, DesignNode node);
  Future<void> openLink(dynamic value);
  void require(String v, String error);
  void validateEmail(String v);
  void validatePassword(String v);
  int year(String v);
  String normalizeUrl(String v);
  String? emptyNull(String v);
  List<String> lines(String v);
}

class ConfigMissing extends StatelessWidget {
  const ConfigMissing({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Konfigurasi Supabase belum lengkap. Isi SUPABASE_URL dan SUPABASE_ANON_KEY pada konfigurasi aplikasi, lalu jalankan kembali.',
              style: TextStyle(fontSize: 18),
            ),
          ),
        ),
      ),
    ),
  );
}
