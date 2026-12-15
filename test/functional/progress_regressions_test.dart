import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:fp_tekber_kel5/core/figma/media_gallery.dart';

import '../support/figma_fixture.dart';

final pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII=',
);

class TestPicker extends FilePicker {
  final List<PlatformFile> files;
  TestPicker(this.files);
  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async => FilePickerResult(files);
}

class FailingUploadRepository extends KoneksiRepository {
  int attempts = 0;
  FailingUploadRepository(Map<String, List<JsonRow>> local)
    : super(local: local);
  @override
  Future<String> upload(
    String bucket,
    String name,
    Uint8List bytes, {
    int maxMB = 10,
    String? parentId,
  }) async {
    if (++attempts == 2) throw StateError('Koneksi unggah terputus.');
    return super.upload(bucket, name, bytes, maxMB: maxMB, parentId: parentId);
  }
}

Future<void> mount(WidgetTester tester, AppState state) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(FigmaApp(state: state));
  await tester.pumpAndSettle();
}

Future<void> finish(WidgetTester tester, AppState s) async {
  await tester.pumpWidget(const SizedBox());
  s.dispose();
}

Finder node(String id) =>
    find.byWidgetPredicate((w) => w is NodeWidget && w.node.baseId == id);

void main() {
  prepareFigmaTests();
  setUp(() => FilePicker.platform = TestPicker([]));
  testWidgets('Selected alumni role opens the alumni identity form', (
    tester,
  ) async {
    final s = AppState(fixture(), catalog, initial: 'AUTH-07');
    await mount(tester, s);
    await tester.tap(find.text('Alumni'));
    await tester.pumpAndSettle();
    expect(s.role, 'alumni');
    expect(s.view.find('2481:6163')!.children, isNotEmpty);
    expect(s.view.find('2481:6151')!.children, isEmpty);
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();
    expect(s.screen, 'AUTH-09');
    await finish(tester, s);
  });
  testWidgets('Portfolio add, edit and delete act on the selected portfolio', (
    tester,
  ) async {
    final repo = fixture()..demoSignedIn = true;
    final s = AppState(repo, catalog, initial: 'PRT-01');
    await mount(tester, s);
    await tester.tap(node('2481:10207'));
    await tester.pumpAndSettle();
    expect(s.screen, 'PRT-03');
    expect(find.text('Edit portofolio'), findsNothing);
    await s.go('PRT-01', root: true);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Website Toko Kopi Jaya'));
    await tester.pumpAndSettle();
    final id = s.selected['portfolio']!['id'];
    await tester.tap(node('2481:10356'));
    await tester.pumpAndSettle();
    expect(s.screen, 'PRT-04');
    expect(s.value('title'), 'Website Toko Kopi Jaya');
    await s.go('PRT-02');
    await tester.pumpAndSettle();
    await tester.tap(node('2481:10360'));
    await tester.pumpAndSettle();
    expect(s.screen, 'PRT-05');
    await tester.tap(find.text('Hapus portofolio').last);
    await tester.pumpAndSettle();
    expect(s.screen, 'PRT-01');
    expect(repo.local['portfolios']!.any((r) => r['id'] == id), false);
    expect(repo.local['portfolios']!.length, 2);
    await finish(tester, s);
  });
  testWidgets('Uploaded portfolio images and fields survive save and reload', (
    tester,
  ) async {
    final original = FilePicker.platform;
    addTearDown(() => FilePicker.platform = original);
    FilePicker.platform = TestPicker([
      for (var i = 0; i < 3; i++)
        PlatformFile(name: 'foto$i.png', bytes: pixel, size: pixel.length),
    ]);
    final repo = fixture()..demoSignedIn = true;
    final s = AppState(repo, catalog, initial: 'PRT-03');
    s.forms['PRT-03'] = {
      'title': 'Aplikasi Alumni',
      'description': 'Proyek kelompok',
      'category': 'Mobile Dev',
      'team': 'Kelompok 5',
      'tools': 'VS Code, Flutter',
      'technologies': 'Dart, SQL',
    };
    await mount(tester, s);
    await tester.tap(
      find
          .byWidgetPredicate(
            (w) => w is NodeWidget && w.node.name == 'div.upload',
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(s.draftUploads['portfolio-files']!.length, 3);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(s.error, isNull);
    expect(s.screen, 'PRT-01');
    await tester.tap(find.text('Aplikasi Alumni'));
    await tester.pumpAndSettle();
    final row = s.selected['portfolio']!;
    expect(row['team'], 'Kelompok 5');
    expect(row['tools'], ['VS Code', 'Flutter']);
    expect(row['technologies'], ['Dart', 'SQL']);
    expect(row['_images'].length, 3);
    expect(find.text('1/3'), findsOneWidget);
    await tester.drag(find.byType(PageView).first, const Offset(-320, 0));
    await tester.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget);
    await tester.tap(find.byType(DesignGallery));
    await tester.pumpAndSettle();
    expect(find.byType(MediaViewer), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup foto'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await finish(tester, s);
  });
  testWidgets(
    'Failed multi-file upload rolls back the new portfolio and preserves the form',
    (tester) async {
      final original = FilePicker.platform;
      addTearDown(() => FilePicker.platform = original);
      FilePicker.platform = TestPicker([
        for (var i = 0; i < 2; i++)
          PlatformFile(name: 'foto$i.png', bytes: pixel, size: pixel.length),
      ]);
      final repo = FailingUploadRepository(fixture().local)
        ..demoSignedIn = true;
      final count = repo.local['portfolios']!.length;
      final s = AppState(repo, catalog, initial: 'PRT-03');
      s.forms['PRT-03'] = {'title': 'Draft belum tersimpan'};
      await mount(tester, s);
      await tester.tap(
        find
            .byWidgetPredicate(
              (w) => w is NodeWidget && w.node.name == 'div.upload',
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(s.screen, 'PRT-03');
      expect(s.error, contains('terputus'));
      expect(repo.local['portfolios']!.length, count);
      expect(repo.memoryFiles, isEmpty);
      expect(s.value('title'), 'Draft belum tersimpan');
      await finish(tester, s);
    },
  );
  testWidgets(
    'Mentoring status filters work and every request can be scrolled to',
    (tester) async {
      final repo = fixture()..demoSignedIn = true;
      repo.local['mentoring_requests'] = [
        for (var i = 0; i < 16; i++)
          {
            'id': 'req$i',
            'student_id': repo.uid,
            'mentor_id': repo.local['mentors']!.first['user_id'],
            'goals': 'Sesi mentoring $i',
            'status': i.isEven ? 'pending' : 'accepted',
            'created_at': DateTime.now().toIso8601String(),
          },
      ];
      final s = AppState(repo, catalog, initial: 'MEN-04');
      await mount(tester, s);
      await tester.ensureVisible(find.text('Sesi mentoring 15'));
      await tester.pumpAndSettle();
      expect(find.text('Sesi mentoring 15').hitTestable(), findsOneWidget);
      await tester.ensureVisible(node('2481:11292'));
      await tester.pumpAndSettle();
      await tester.tap(node('2481:11292'));
      await tester.pumpAndSettle();
      expect(s.category, 'Diterima');
      expect(find.text('Sesi mentoring 0'), findsNothing);
      expect(find.text('Sesi mentoring 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await finish(tester, s);
    },
  );
  testWidgets(
    'Notification unread filter, pagination and accept update the visible state',
    (tester) async {
      final repo = fixture()..demoSignedIn = true;
      repo.local['connection_requests'] = [
        {
          'id': 'connect1',
          'sender_id': 'other',
          'recipient_id': repo.uid,
          'status': 'pending',
        },
      ];
      repo.local['notifications'] = [
        for (var i = 0; i < 25; i++)
          {
            'id': 'notice$i',
            'user_id': repo.uid,
            'title': i == 0 ? 'Permintaan koneksi' : 'Notifikasi $i',
            'body': 'Pesan $i',
            'created_at': DateTime.utc(
              2026,
              12,
              15,
              9,
              0,
              25 - i,
            ).toIso8601String(),
            'read_at': i == 1 ? '2026-12-01' : null,
            if (i == 0) 'resource_type': 'connection',
            if (i == 0) 'resource_id': 'connect1',
          },
      ];
      final s = AppState(repo, catalog, initial: 'HOME-02');
      await mount(tester, s);
      expect(s.data['notifications']!.length, 20);
      await tester.tap(find.text('Terima'));
      await tester.pumpAndSettle();
      expect(repo.local['connection_requests']!.first['status'], 'accepted');
      expect(find.text('Terima'), findsNothing);
      expect(find.text('Diterima'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Muat notifikasi lainnya'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Muat notifikasi lainnya'));
      await tester.pumpAndSettle();
      expect(s.data['notifications']!.length, 25);
      await tester.ensureVisible(find.textContaining('Belum dibaca ('));
      await tester.tap(find.textContaining('Belum dibaca ('));
      await tester.pumpAndSettle();
      expect(s.category, 'Belum dibaca');
      expect(s.data['notifications']!.every((r) => r['read_at'] == null), true);
      await finish(tester, s);
    },
  );
  testWidgets('Activity category filters select the requested category', (
    tester,
  ) async {
    final repo = fixture()..demoSignedIn = true;
    final s = AppState(repo, catalog, initial: 'IKS-01');
    await mount(tester, s);
    await tester.tap(find.text('Workshop').first);
    await tester.pumpAndSettle();
    expect(s.category, 'Workshop');
    final cards = s.view.walk.where(
      (n) => n.name == 'div.card' && n.values['recordKind'] == 'activity',
    );
    expect(
      cards.length,
      repo.local['activities']!
          .where((a) => a['category'] == 'workshop')
          .length,
    );
    expect(tester.takeException(), isNull);
    await finish(tester, s);
  });
  testWidgets('CV can be uploaded directly from a referral request', (
    tester,
  ) async {
    final original = FilePicker.platform;
    addTearDown(() => FilePicker.platform = original);
    FilePicker.platform = TestPicker([
      PlatformFile(
        name: 'CV_Yossi.pdf',
        bytes: Uint8List.fromList([37, 80, 68, 70]),
        size: 4,
      ),
    ]);
    final repo = fixture()..demoSignedIn = true;
    final s = AppState(repo, catalog, initial: 'JOB-03');
    s.selected['job'] = repo.local['jobs']!.first;
    await mount(tester, s);
    await tester.tap(find.text('Ganti'));
    await tester.pumpAndSettle();
    expect(s.screen, 'JOB-03');
    expect(s.data['cv_documents']!.single['file_name'], 'CV_Yossi.pdf');
    expect(find.text('CV_Yossi.pdf'), findsOneWidget);
    await finish(tester, s);
  });
  testWidgets(
    'Published activity shows uploaded documentation, not a template image',
    (tester) async {
      final original = FilePicker.platform;
      addTearDown(() => FilePicker.platform = original);
      FilePicker.platform = TestPicker([
        for (var i = 0; i < 4; i++)
          PlatformFile(name: 'acara$i.png', bytes: pixel, size: pixel.length),
      ]);
      final repo = fixture()..demoSignedIn = true;
      final s = AppState(repo, catalog, initial: 'IKS-03');
      s.forms['IKS-03'] = {
        'title': 'Reuni Alumni Baru',
        'category': 'seminar',
        'starts_at': '2027-01-12',
        'time': '10:00',
        'description': 'Kegiatan bersama alumni',
        'location': 'Gedung SI ITS',
        'link': 'https://example.com/reuni',
      };
      await mount(tester, s);
      await tester.tap(
        find
            .byWidgetPredicate(
              (w) => w is NodeWidget && w.node.name == 'div.upload',
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(s.draftUploads['activity-photos']?.length, 4);
      await tester.tap(find.text('Publikasikan'));
      await tester.pumpAndSettle();
      expect(s.error, isNull);
      expect(s.screen, 'IKS-01');
      await tester.tap(find.text('Reuni Alumni Baru'));
      await tester.pumpAndSettle();
      expect(s.screen, 'IKS-02');
      expect(
        s.selected['activity']!['_images'].length,
        4,
        reason: jsonEncode({
          'photos': repo.local['activity_photos'],
          'selected': s.selected['activity'],
        }),
      );
      expect(find.text('1/4'), findsOneWidget);
      expect(find.text('4 foto'), findsOneWidget);
      final link = s.view.find('2481:12900')!;
      expect(link.values['url'], 'https://example.com/reuni');
      await tester.drag(find.byType(PageView).first, const Offset(-320, 0));
      await tester.pumpAndSettle();
      expect(find.text('2/4'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await finish(tester, s);
    },
  );
  testWidgets(
    'Filter drafts do not change the applied directory filter until submitted',
    (tester) async {
      final repo = fixture()..demoSignedIn = true;
      repo.local['skills'] = [
        {'id': 'skill1', 'name': 'Keahlian Baru'},
      ];
      final s = AppState(repo, catalog, initial: 'DIR-03');
      await mount(tester, s);
      await s.go('DIR-07');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keahlian Baru'));
      await tester.pumpAndSettle();
      expect(s.filterSkills, contains('Keahlian Baru'));
      expect(s.chosenSkills, isEmpty);
      await s.back();
      await tester.pumpAndSettle();
      expect(s.chosenSkills, isEmpty);
      expect(s.directoryType, 'alumni');
      await s.go('DIR-01');
      await tester.pumpAndSettle();
      await s.go('DIR-07');
      await tester.pumpAndSettle();
      expect(s.directoryType, 'mahasiswa');
      expect(
        s.directoryResults().every((r) => r['account_type'] == 'mahasiswa'),
        true,
      );
      await finish(tester, s);
    },
  );
  testWidgets(
    'Profile photo displays the uploaded image while preserving entered profile fields',
    (tester) async {
      final original = FilePicker.platform;
      addTearDown(() => FilePicker.platform = original);
      FilePicker.platform = TestPicker([
        PlatformFile(name: 'avatar.png', bytes: pixel, size: pixel.length),
      ]);
      final repo = fixture()..demoSignedIn = true;
      final s = AppState(repo, catalog, initial: 'ACC-03');
      await mount(tester, s);
      final name = s.value('full_name');
      await tester.tap(find.text('Ubah foto'));
      await tester.pumpAndSettle();
      expect(s.me['avatar_path'], endsWith('.png'));
      expect(
        s.view.find('2481:7386')!.values['remoteImage'],
        startsWith('data:image/png'),
      );
      expect(s.value('full_name'), name);
      await finish(tester, s);
    },
  );
  testWidgets('Failed replacement leaves the saved portfolio unchanged', (
    tester,
  ) async {
    final original = FilePicker.platform;
    addTearDown(() => FilePicker.platform = original);
    FilePicker.platform = TestPicker([
      for (var i = 0; i < 2; i++)
        PlatformFile(name: 'foto$i.png', bytes: pixel, size: pixel.length),
    ]);
    final repo = FailingUploadRepository(fixture().local)..demoSignedIn = true;
    final old = Map<String, dynamic>.from(repo.local['portfolios']!.first);
    final s = AppState(repo, catalog, initial: 'PRT-04');
    s.selected['portfolio'] = old;
    s.forms['PRT-04'] = {
      'title': 'Judul pengganti',
      'description': 'Perubahan belum tersimpan',
    };
    await mount(tester, s);
    await tester.tap(
      find
          .byWidgetPredicate(
            (w) => w is NodeWidget && w.node.name == 'div.upload',
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan perubahan'));
    await tester.pumpAndSettle();
    expect(s.screen, 'PRT-04');
    expect(s.error, contains('terputus'));
    expect(
      repo.local['portfolios']!.firstWhere(
        (r) => r['id'] == old['id'],
      )['title'],
      old['title'],
    );
    expect(repo.memoryFiles, isEmpty);
    await finish(tester, s);
  });
}
