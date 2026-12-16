part of 'data_binding.dart';

DesignNode _insertRow(DesignNode root, DesignNode row, {bool first = false}) {
  final content = root.children
      .where((n) => n.name == 'div.content')
      .firstOrNull;
  if (content == null) return root;
  final height = row.height + 12;
  return replaceSized(
    root,
    content.baseId,
    content.copy(
      values: {'h': content.height + height},
      children: [
        if (first) row.copy(values: {'y': 12.0}),
        for (final child in content.children)
          first ? child.copy(values: {'y': child.y + height}) : child,
        if (!first) row.copy(values: {'y': content.height - 4}),
      ],
    ),
  );
}

DesignNode _fileButton(
  String id,
  String label,
  String action, {
  JsonRow? row,
  String? bucket,
}) => DesignNode({
  'id': id,
  'name': 'attachment',
  'action': action,
  'x': 16.0,
  'w': 358.0,
  'h': 48.0,
  'text': label,
  'storagePath': row?['cv_storage_path'] ?? row?['storage_path'],
  'fileName': row?['cv_file_name'] ?? row?['file_name'],
  'bucket': bucket,
});

DesignNode _fitText(DesignNode root, String id) {
  final n = root.find(id);
  if (n == null || n.text == null || n.text!.isEmpty) return root;
  final font = (n.values['fontSize'] as num? ?? 14).toDouble();
  final leading = (n.values['lineHeight'] as num? ?? font * 1.2).toDouble();
  final weight = ((n.values['weight'] as num? ?? 400).toInt() ~/ 100 - 1).clamp(
    0,
    8,
  );
  final text = painting.TextPainter(
    text: painting.TextSpan(
      text: n.text,
      style: painting.TextStyle(
        fontFamily: 'WorkSans',
        fontSize: font,
        fontWeight: painting.FontWeight.values[weight],
        height: leading / font,
        letterSpacing: (n.values['letterSpacing'] as num? ?? 0).toDouble(),
      ),
    ),
    textDirection: painting.TextDirection.ltr,
  )..layout(maxWidth: n.width);
  final h = text.computeLineMetrics().length * leading;
  text.dispose();
  return h <= n.height
      ? root
      : replaceSized(root, id, n.copy(values: {'h': h}));
}

DesignNode bindDocumentsAndDirectory(AppState s, DesignNode root) {
  final screen = s.screen;
  if (screen == 'PRT-02') {
    root = root.map(
      (n) => switch (n.baseId) {
        '2481:10377' => n.copy(values: {'w': 102.0}),
        '2481:10378' => n.copy(values: {'w': 78.0, 'align': 'center'}),
        '2481:10379' => n.copy(values: {'w': 248.0, 'x': 110.0}),
        '2481:10380' => n.copy(values: {'w': 248.0}),
        _ => n,
      },
    );
    root = _fitText(_fitText(root, '2481:10382'), '2481:10384');
  }
  if (screen == 'IKS-02') {
    root = _fitText(_fitText(root, '2481:12853'), '2481:12884');
  }
  final person = s.selected['person'];
  final sample = person?['_sample'] != null;
  if (screen == 'DIR-10' &&
      person != null &&
      (person['experiences'] as List? ?? []).length < 2) {
    final timeline = root.find('2481:9885');
    if (timeline != null) {
      root = replaceSized(
        root,
        timeline.baseId,
        timeline.copy(
          values: {'h': 98.0},
          children: timeline.children
              .where((n) => n.baseId != '2481:9897')
              .map(
                (n) => n.map(
                  (c) => c.baseId == '2481:9889'
                      ? c.copy(values: {'opacity': 0.0})
                      : c,
                ),
              )
              .toList(),
        ),
      );
    }
  }
  if (screen == 'IKS-02') {
    root = root.map(
      (n) => n.baseId == '2481:12889'
          ? n.copy(values: {'x': 281.0, 'w': 77.0})
          : n.baseId == '2481:12890'
          ? n.copy(values: {'w': 77.0, 'align': 'right'})
          : n,
    );
  }
  if (screen == 'DIR-12' && s.directoryType == 'alumni') {
    final buttons = root.find('2481:10129');
    if (buttons != null) {
      root = replaceSized(
        root,
        buttons.baseId,
        buttons.copy(
          values: {'h': buttons.height + 60},
          children: [
            ...buttons.children,
            DesignNode({
              'id': 'directory-open-examples',
              'name': 'div.btn',
              'action': 'directory-open-examples',
              'text': 'Lihat data contoh',
              'x': 0.0,
              'y': buttons.height + 12,
              'w': buttons.width,
              'h': 48.0,
              'fontSize': 14.0,
              'weight': 600,
              'align': 'center',
              'radius': 8.0,
              'color': 0xff006481,
              'bg': 0xffe8f5f8,
              'border': 0xffbed3db,
            }),
          ],
        ),
      );
    }
  }
  if (screen.startsWith('DIR-') && screen != 'DIR-12') {
    final count = s.directoryResults().length;
    final kind = s.directoryType == 'alumni' ? 'alumni' : 'mahasiswa';
    final keyword = s.value('keyword').trim();
    final criteria = s.appliedCriteria;
    root = root.map((n) {
      if (n.baseId == '2481:9446') return n.copy(children: []);
      if (n.baseId == '2481:8998') return n.copy(values: {'w': 330.0});
      if (['2481:9295', '2481:9406', '2481:9728'].contains(n.baseId)) {
        final tail = keyword.isEmpty ? '' : ' untuk “$keyword”';
        return n.copy(values: {'text': '$count $kind ditemukan$tail'});
      }
      if (n.baseId == '2481:10040') {
        return n.copy(
          values: {
            'text':
                'Belum ada $kind yang sesuai dengan “$keyword”. Coba kata kunci lain atau hapus filter.',
          },
        );
      }
      if (n.baseId == '2481:9718') {
        return n.copy(
          values: {
            'text': '${criteria.length}',
            'x': 0.0,
            'w': 20.0,
            'align': 'center',
          },
        );
      }
      if (n.baseId == '2481:9717') {
        return n.copy(
          values: {
            'x': 26.0,
            'y': 1.0,
            'opacity': criteria.isEmpty ? 0.0 : 1.0,
          },
        );
      }
      if (n.baseId == '2481:9726' && criteria.isEmpty) {
        return n.copy(values: {'text': 'Kembali ke daftar'});
      }
      if (n.baseId == '2481:9719') {
        var x = 0.0;
        final items = <DesignNode>[];
        for (final e in criteria.entries) {
          final label = '${e.value}  ×';
          final w = math.min(330.0, label.length * 7.4 + 26);
          items.add(
            DesignNode({
              'id': 'filter-${e.key}',
              'name': 'span.chip',
              'criterion': e.key,
              'x': x,
              'y': 0.0,
              'w': w,
              'h': 36.0,
              'bg': 0xffd7f1fc,
              'radius': 18.0,
              'text': label,
              'fontSize': 13.0,
              'align': 'center',
              'weight': 600,
              'color': 0xff00566b,
            }),
          );
          x += w + 8;
        }
        if (items.isEmpty) {
          return n.copy(
            values: {'text': 'Semua $kind', 'fontSize': 14.0},
            children: [],
          );
        }
        return n.copy(values: {'name': 'div.scrollx'}, children: items);
      }
      if (n.baseId == '2481:9538' && s.exampleDirectory) {
        return n.copy(
          values: {'text': 'Pilih kriteria dari profil alumni contoh.'},
        );
      }
      if (n.baseId == '2481:9538' && kind == 'mahasiswa') {
        return n.copy(
          values: {'text': 'Pilih kriteria mahasiswa yang ingin kamu temukan.'},
        );
      }
      if (n.baseId == '2481:9532' && kind == 'mahasiswa') {
        return n.copy(values: {'text': 'Filter talenta'});
      }
      if (['2481:9824', '2481:9828'].contains(n.baseId)) {
        return n.copy(values: {'w': 182.0});
      }
      if (n.baseId == '2481:9896') return n.copy(values: {'w': 298.0});
      if (n.baseId == '2481:9932' || n.baseId == '2481:8874') {
        return n.copy(values: {'action': 'view-projects'});
      }
      if (n.baseId == '2481:8857') return n.copy(values: {'action': 'view-cv'});
      if (n.baseId == '2481:9921' && sample) {
        return n.copy(
          values: {
            'text':
                'S1 Sistem Informasi   ·   ${person?['entry_year']} – ${person?['graduation_year']}',
          },
        );
      }
      return n;
    });
    if (s.exampleDirectory &&
        !['DIR-07', 'DIR-08', 'DIR-10', 'DIR-02'].contains(screen)) {
      root = _insertRow(
        root,
        DesignNode({
          'id': 'sample-banner',
          'name': 'sample-banner',
          'x': 16.0,
          'w': 358.0,
          'h': 36.0,
          'text': s.directoryExamplesOnly
              ? 'Data contoh · Coba muat data asli'
              : 'Data contoh · Profil fiktif',
          if (s.directoryExamplesOnly) 'action': 'directory-reload-live',
          'fontSize': 13.0,
          'weight': 600,
          'align': 'center',
          'radius': 10.0,
          'color': 0xff005166,
          'bg': 0xffd9f2f9,
        }),
        first: true,
      );
    }
  }
  if (screen == 'DIR-10' && sample) {
    for (final id in [
      '2481:9826',
      '2481:9894',
      '2481:9896',
      '2481:9904',
      '2481:9906',
    ]) {
      root = _fitText(root, id);
    }
  }
  if ((['DIR-02', 'DIR-10'].contains(screen) && person != null) ||
      screen == 'ACC-02') {
    final p = screen == 'ACC-02' ? s.me : person!;
    final canReadCv =
        screen == 'DIR-10' && (p['show_cv'] == true || p['id'] == s.repo.uid);
    final hasBio = str(p['bio'], '').trim().isNotEmpty;
    if (hasBio || canReadCv || p['_sample'] != null) {
      root = _insertRow(
        root,
        DesignNode({
          'id': 'profile-files',
          'name': 'profile-files',
          'x': 16.0,
          'w': 358.0,
          'h': p['_sample'] != null ? 76.0 : 48.0,
          'example': p['_sample'] != null,
          'bio': hasBio,
          'cv': canReadCv,
        }),
        first: true,
      );
    }
  }
  final cv = s.data['cv_documents']?.firstOrNull;
  if (screen == 'ACC-08') {
    root = root.map((n) {
      if (n.baseId == '2481:7909') {
        return n.copy(
          children: [
            _fileButton(
              'cv-document',
              cv == null ? 'CV belum tersedia' : str(cv['file_name']),
              'own-cv',
            ).copy(values: {'y': 16.0, 'disabled': cv == null}),
          ],
        );
      }
      if (n.baseId == '2481:7904') {
        return n.copy(values: {'action': 'own-cv', 'disabled': cv == null});
      }
      return n;
    });
  }
  if ((screen == 'JOB-03' || screen == 'ACC-07') && cv != null) {
    root = root.map(
      (n) => ['2481:12066', '2481:7787'].contains(n.baseId)
          ? n.copy(values: {'action': 'own-cv'})
          : n,
    );
  }
  if (['MEN-02', 'MEN-03', 'MEN-05', 'JOB-04'].contains(screen)) {
    final selected = screen == 'MEN-02'
        ? s.forms[screen]
        : s.selected[screen == 'JOB-04' ? 'referral' : 'mentoring'];
    if (selected?['cv_storage_path'] != null &&
        selected!['cv_storage_path'] != '') {
      root = _insertRow(
        root,
        _fileButton(
          'attachment-request',
          str(selected['cv_file_name'], 'Lampiran CV'),
          'cv-link',
          row: selected,
        ),
        first: true,
      );
    }
  }
  if (screen == 'PRT-02') {
    final files = s.selected['portfolio']?['portfolio_files'] as List? ?? [];
    for (final f in files.where((r) => r['mime_type'] == 'application/pdf')) {
      root = _insertRow(
        root,
        _fileButton(
          'portfolio-${f['id']}',
          str(f['file_name'], 'Lampiran PDF'),
          'file-link',
          row: Map<String, dynamic>.from(f),
          bucket: 'portfolio-files',
        ),
      );
    }
  }
  return root;
}
