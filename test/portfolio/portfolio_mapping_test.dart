import 'package:fp_tekber_kel5/app/progress/data_binding.dart';
import 'package:fp_tekber_kel5/core/figma/media_gallery.dart';
import 'package:fp_tekber_kel5/features/portfolio/models/portfolio.dart';
import 'package:fp_tekber_kel5/features/portfolio/models/portfolio_draft.dart';

import '../support/figma_fixture.dart';

const _png =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

void main() {
  group('Pemetaan data portofolio', () {
    test('data lama: kategori dipisah dari keahlian', () {
      final row = <String, dynamic>{
        'technologies': ['UI/UX', 'Figma', 'Flutter'],
      };
      normalizePortfolio(row);
      expect(row['category'], 'UI/UX');
      expect(row['technologies'], ['Figma', 'Flutter']);
      expect(row['tools'], isEmpty);
    });

    test('data lama tanpa kategori dikenal tidak diubah dan tidak error', () {
      final row = <String, dynamic>{
        'technologies': ['Figma', 'Flutter'],
      };
      normalizePortfolio(row);
      expect(row['category'], 'Lainnya');
      expect(row['technologies'], ['Figma', 'Flutter']);
    });

    test('data baru: keahlian bernama sama dengan kategori tidak dibuang', () {
      final row = <String, dynamic>{
        'category': 'Lainnya',
        'technologies': ['Data', 'SQL'],
        'tools': ['Excel'],
      };
      normalizePortfolio(row);
      expect(row['category'], 'Lainnya');
      expect(row['technologies'], ['Data', 'SQL']);
      expect(row['tools'], ['Excel']);
    });

    test('joined memberi tanda strip untuk daftar kosong', () {
      expect(joined(null), '—');
      expect(joined(<String>[]), '—');
      expect(joined(['Figma', 'Flutter']), 'Figma, Flutter');
    });

    test('model Portfolio memisahkan kategori, tim, tools, dan keahlian', () {
      final base = {
        'id': 'p1',
        'user_id': 'u1',
        'title': 'Judul',
        'created_at': '2026-12-01T00:00:00Z',
      };
      final fresh = Portfolio.fromMap({
        ...base,
        'category': 'Web Dev',
        'team': 'Kelompok 5',
        'tools': ['Figma'],
        'technologies': ['Prototyping'],
      });
      expect(fresh.categoryLabel, 'Web Dev');
      expect(fresh.team, 'Kelompok 5');
      expect(fresh.tools, ['Figma']);
      expect(fresh.skillLabels, ['Prototyping']);

      final legacy = Portfolio.fromMap({
        ...base,
        'technologies': ['Data', 'SQL'],
      });
      expect(legacy.categoryLabel, 'Data');
      expect(legacy.skillLabels, ['SQL']);
      expect(legacy.tools, isEmpty);
    });

    test('draft tidak lagi memasukkan kategori ke daftar keahlian', () {
      const draft = PortfolioDraft(
        title: 'A',
        description: 'B',
        category: 'UI/UX',
        skills: ['Figma'],
      );
      expect(draft.technologies, ['Figma']);
    });
  });

  group('Galeri gambar', () {
    testWidgets('penunjuk mengikuti jumlah dan geser gambar', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 300,
            height: 200,
            child: DesignGallery(
              images: const [_png, _png, _png],
              onOpen: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('1/3'), findsOneWidget);
      await tester.drag(
        find.byType(PageView),
        Offset(-tester.getSize(find.byType(PageView)).width * 0.8, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('2/3'), findsOneWidget);
    });

    testWidgets('tanpa gambar tidak ada angka penunjuk', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 300,
            height: 200,
            child: DesignGallery(images: const [], onOpen: (_) {}),
          ),
        ),
      );
      expect(find.textContaining('/'), findsNothing);
    });
  });
}
