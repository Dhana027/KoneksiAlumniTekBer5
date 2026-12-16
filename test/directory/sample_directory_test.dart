import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fp_tekber_kel5/core/documents/attachment_data.dart';
import 'package:fp_tekber_kel5/core/documents/attachment_viewer.dart';
import 'package:fp_tekber_kel5/core/figma/media_gallery.dart';

import '../support/api_harness.dart';
import '../support/figma_fixture.dart';

class CaptureSave extends FilePicker {
  String? name;
  Uint8List? content;
  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    name = fileName;
    content = bytes;
    return fileName;
  }
}

void main() {
  prepareFigmaTests();
  test(
    'Empty alumni view uses local examples without writing to Supabase',
    () async {
      final api = ApiHarness((req) {
        expect(req.method, 'GET');
        if (req.url.path.endsWith('skills')) return reply([]);
        expect(req.url.path, '/rest/v1/member_directory');
        return reply([
          {'account_type': 'mahasiswa', 'id': selfId},
        ]);
      });
      addTearDown(api.close);
      await api.login();
      final s = AppState(api.repo, catalog, initial: 'DIR-03');
      await s.loadScreen();
      expect(s.exampleDirectory, true);
      expect(s.directoryResults(), hasLength(6));
      expect(s.directoryResults('tidak ada'), isEmpty);
      expect(s.directoryYears, containsAll(['2018', '2020', '2022']));
      expect(s.skillOptions, containsAll(['SQL', 'Figma', 'Flutter']));
      s.selected['person'] = s.directoryResults().first;
      s.selected['portfolio_owner'] = s.selected['person']!;
      await s.go('PRT-01');
      expect(s.data['portfolios']!.single['_images'], [
        'assets/samples/raka-project.png',
      ]);
      expect(api.requests, hasLength(2));
      s.dispose();
    },
  );
  test(
    'A filtered empty search never inserts examples if live alumni exist',
    () async {
      final api = ApiHarness((req) {
        if (req.url.path.endsWith('member_directory')) {
          return reply([
            {
              'id': otherId,
              'full_name': 'Anggota asli',
              'account_type': 'alumni',
              'entry_year': 2020,
            },
          ]);
        }
        if (req.url.path.endsWith('skills')) return reply([]);
        expect(req.url.path, '/rest/v1/rpc/search_members');
        expect(body(req)['p_query'], 'Raka');
        return reply([]);
      });
      addTearDown(api.close);
      await api.login();
      final s = AppState(api.repo, catalog, initial: 'DIR-03')
        ..field('keyword', 'Raka');
      await s.loadScreen();
      expect(s.error, isNull);
      expect(s.exampleDirectory, false);
      expect(s.directoryResults(), isEmpty);
      expect(s.directoryYears, ['2020']);
      s.dispose();
    },
  );
  test('Sample profiles have their own documents and previews', () async {
    final repo = fixture();
    final names = <String>{};
    for (final r in repo.local['directory']!) {
      final a = await repo.sampleCv(r);
      expect(names.add(a.name), true);
      expect(utf8.decode(a.bytes.take(5).toList()), '%PDF-');
      expect(a.preview!.take(4), [137, 80, 78, 71]);
      if (r['account_type'] == 'alumni') {
        for (final base in [r['_biography'], r['_project']['_brief']]) {
          final attachment = await samplePdf(base, 'Contoh.pdf');
          expect(utf8.decode(attachment.bytes.take(5).toList()), '%PDF-');
          expect(attachment.preview!.take(4), [137, 80, 78, 71]);
        }
        expect(r['_sample_greeting'], isNotEmpty);
        expect(r['experiences'], hasLength(2));
      }
      expect((await assetBytes(r['_project']['_cover'])).take(4), [
        137,
        80,
        78,
        71,
      ]);
    }
  });
  test('DOCX preview reads the actual document paragraphs', () {
    const xml =
        '<w:document xmlns:w="urn:test"><w:body><w:p><w:r><w:t>Ayu</w:t></w:r></w:p><w:p><w:r><w:t>Data Analyst</w:t></w:r></w:p></w:body></w:document>';
    final archive = Archive()
      ..addFile(ArchiveFile.string('word/document.xml', xml));
    expect(
      docxText(Uint8List.fromList(ZipEncoder().encode(archive))),
      'Ayu\n\nData Analyst',
    );
    expect(downloadName('docs/cv?baru.pdf'), 'cv_baru.pdf');
  });
  test('Private CV downloads use the selected storage object', () async {
    final api = ApiHarness((req) {
      expect(req.method, 'GET');
      expect(req.url.path, endsWith('/cv/$selfId/asli.pdf'));
      return Response('%PDF-file-asli', 200);
    });
    addTearDown(api.close);
    await api.login();
    final file = await api.repo.storedAttachment(
      'cv-documents',
      '$selfId/asli.pdf',
      'Pilihan.pdf',
    );
    expect(file.name, 'Pilihan.pdf');
    expect(utf8.decode(file.bytes), '%PDF-file-asli');
  });
  testWidgets(
    'Apply, remove and clear real filter criteria including a keyword',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final s = AppState(fixture(), catalog, initial: 'DIR-03');
      await tester.pumpWidget(FigmaApp(state: s));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Nusa');
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is NodeWidget && w.node.baseId == '2481:8986',
        ),
      );
      await tester.pumpAndSettle();
      expect(s.screen, 'DIR-07');
      await tester.tap(find.text('SQL'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tampilkan 1 hasil'));
      await tester.pumpAndSettle();
      expect(s.screen, 'DIR-09');
      expect(find.text('Raka Pratama'), findsOneWidget);
      expect(find.text('Arga Putra'), findsNothing);
      await tester.tap(find.text('SQL  ×'));
      await tester.pumpAndSettle();
      expect(s.directoryResults(), hasLength(2));
      expect(find.text('Arga Putra'), findsOneWidget);
      expect(s.chosenSkills, isEmpty);
      await tester.pumpWidget(const SizedBox());
      s.dispose();
    },
  );
  testWidgets(
    'Open sample biography, CV and project documents and try local chat',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMessageHandler('flutter/assets', (message) async {
        final name = utf8.decode(
          message!.buffer.asUint8List(
            message.offsetInBytes,
            message.lengthInBytes,
          ),
        );
        if (!name.startsWith('assets/samples/')) return null;
        return ByteData.sublistView(File(name).readAsBytesSync());
      });
      final saved = CaptureSave();
      FilePicker.platform = saved;
      final s = AppState(fixture(), catalog, initial: 'DIR-03');
      await tester.pumpWidget(FigmaApp(state: s));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lihat profil').first);
      await tester.pumpAndSettle();
      expect(s.screen, 'DIR-10');
      await tester.tap(find.text('Lihat biografi'));
      await tester.pumpAndSettle();
      expect(find.text('Biografi_Raka_Pratama.pdf'), findsOneWidget);
      await tester.tap(find.text('Unduh PDF'));
      await tester.pumpAndSettle();
      expect(
        saved.content,
        File('assets/samples/raka-biography.pdf').readAsBytesSync(),
      );
      await tester.tap(find.text('Simpan PNG'));
      await tester.pumpAndSettle();
      expect(
        saved.content,
        File('assets/samples/raka-biography.png').readAsBytesSync(),
      );
      await tester.tap(find.byTooltip('Tutup pratinjau'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();
      expect(find.text('Menunggu'), findsOneWidget);
      expect(s.sampleInteractions.local['connection_requests'], hasLength(1));

      await tester.tap(find.text('Message'));
      await tester.pumpAndSettle();
      expect(find.text('Raka Pratama · Contoh'), findsOneWidget);
      expect(find.textContaining('Ini percakapan contoh.'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        'Bagaimana proyek dashboard ini?',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(s.sampleInteractions.local['messages'], hasLength(2));
      expect(s.repo.local['messages'], isEmpty);
      Navigator.of(tester.element(find.text('Raka Pratama · Contoh'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lihat CV'));
      await tester.pumpAndSettle();
      expect(find.byType(AttachmentViewer), findsOneWidget);
      await tester.tap(find.text('Unduh PDF'));
      await tester.pumpAndSettle();
      expect(saved.name, 'CV_Raka_Pratama.pdf');
      expect(
        saved.content,
        File('assets/samples/raka-cv.pdf').readAsBytesSync(),
      );
      await tester.tap(find.text('Simpan PNG'));
      await tester.pumpAndSettle();
      expect(
        saved.content,
        File('assets/samples/raka-cv.png').readAsBytesSync(),
      );
      await tester.tap(find.byTooltip('Tutup pratinjau'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Lihat semua'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lihat semua'));
      await tester.pumpAndSettle();
      expect(s.screen, 'PRT-01');
      await tester.tap(find.text('Dashboard retensi pengguna'));
      await tester.pumpAndSettle();
      expect(s.screen, 'PRT-02');
      await tester.tap(find.byType(DesignGallery));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Unduh gambar'));
      await tester.pumpAndSettle();
      expect(
        saved.content,
        File('assets/samples/raka-project.png').readAsBytesSync(),
      );
      await tester.tap(find.byTooltip('Tutup foto'));
      await tester.pumpAndSettle();
      final briefLink = find.text('Lihat ringkasan proyek (PDF)');
      await tester.ensureVisible(briefLink);
      await tester.pumpAndSettle();
      await tester.tap(briefLink);
      await tester.pumpAndSettle();
      expect(
        find.text('Proyek_Dashboard_retensi_pengguna.pdf'),
        findsOneWidget,
      );
      await tester.tap(find.text('Unduh PDF'));
      await tester.pumpAndSettle();
      expect(
        saved.content,
        File('assets/samples/raka-project-brief.pdf').readAsBytesSync(),
      );
      await tester.tap(find.byTooltip('Tutup pratinjau'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      s.dispose();
    },
  );
}
