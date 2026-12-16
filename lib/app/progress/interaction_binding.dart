part of 'data_binding.dart';

DesignNode replaceSized(DesignNode root, String id, DesignNode replacement) {
  if (root.baseId == id) return replacement;
  var delta = 0.0;
  final children = <DesignNode>[];
  for (final child in root.children) {
    final updated = replaceSized(child, id, replacement);
    children.add(updated.copy(values: {'y': updated.y + delta}));
    delta += updated.height - child.height;
  }
  return root.copy(values: {'h': root.height + delta}, children: children);
}

DesignNode withText(DesignNode n, String text) {
  var done = false;
  return n.map((c) {
    if (c.text != null && !done) {
      done = true;
      return c.copy(values: {'text': text});
    }
    return c;
  });
}

DesignNode appendFields(
  DesignNode root,
  Map<String, String> fields, {
  Map<String, String> hints = const {},
}) {
  final content = root.children
      .where((n) => n.name == 'div.content')
      .firstOrNull;
  if (content == null) return root;
  final template = content.children
      .where((n) => n.name == 'div.field')
      .firstOrNull;
  if (template == null) return root;
  var y = content.children.map((c) => c.y + c.height).fold(0.0, math.max) + 16;
  final extra = <DesignNode>[];
  for (final entry in fields.entries) {
    final field = DesignNode(
      {
        'id': 'field-${entry.key}',
        'name': 'div.field',
        'x': 16.0,
        'y': y,
        'w': 358.0,
        'h': 69.0,
      },
      [
        DesignNode({
          'id': 'label-${entry.key}',
          'name': 'label',
          'x': 0.0,
          'y': 0.0,
          'w': 358.0,
          'h': 16.0,
          'fontSize': 13.0,
          'weight': 600,
          'text': entry.value,
        }),
        DesignNode(
          {
            'id': 'input-${entry.key}',
            'name': 'div.input',
            'field': entry.key,
            'x': 0.0,
            'y': 21.0,
            'w': 358.0,
            'h': 48.0,
          },
          [
            DesignNode({
              'id': 'hint-${entry.key}',
              'name': 'hint',
              'x': 15.0,
              'y': 15.0,
              'w': 328.0,
              'h': 18.0,
              'text': hints[entry.key] ?? 'Isi ${entry.value.toLowerCase()}',
              'color': 0xff8a949a,
            }),
          ],
        ),
      ],
    );
    extra.add(field);
    y += 85;
  }
  return replaceSized(
    root,
    content.baseId,
    content.copy(
      values: {'h': y + 8},
      children: [...content.children, ...extra],
    ),
  );
}

DesignNode withCategoryOther(AppState s, DesignNode root) {
  final keys = formFields[s.screen] ?? <String>[];
  final inputs = root.walk
      .where((n) => ['div.input', 'div.textarea'].contains(n.name))
      .toList();
  final keyed = <String, String>{
    for (var i = 0; i < math.min(inputs.length, keys.length); i++)
      inputs[i].baseId: inputs[i].values['field'] as String? ?? keys[i],
  };
  root = root.map(
    (n) => keyed.containsKey(n.baseId) && n.values['field'] == null
        ? n.copy(values: {'field': keyed[n.baseId]})
        : n,
  );
  if (s.value('category') != 'Lainnya') return root;
  final dropdown = root.walk
      .where((n) => n.values['field'] == 'category')
      .firstOrNull;
  if (dropdown == null) return root;
  final field = root.walk
      .where((n) => n.children.any((c) => c.baseId == dropdown.baseId))
      .firstOrNull;
  if (field == null) return root;
  final label = dropdown.children
      .where((c) => c.text != null || c.children.any((g) => g.text != null))
      .firstOrNull;
  if (label == null) return root;
  const gap = 8.0;
  final other = dropdown.copy(
    values: {
      'id': 'category-other',
      'field': 'category_other',
      'y': dropdown.y + dropdown.height + gap,
    },
    children: [withText(label, 'Masukkan pilihan...')],
  );
  return replaceSized(
    root,
    field.baseId,
    field.copy(
      values: {'h': field.height + gap + dropdown.height},
      children: [...field.children, other],
    ),
  );
}

DesignNode dynamicChips(
  DesignNode node,
  List<String> labels, {
  Set<String>? selected,
}) {
  final template = node.children
      .where((c) => c.name == 'span.chip')
      .firstOrNull;
  if (template == null) return node;
  var x = 0.0, y = 0.0;
  final chips = <DesignNode>[];
  for (var i = 0; i < labels.length; i++) {
    final label = labels[i];
    if (label.trim().isEmpty) continue;
    final allowsSelection = selected != null;
    final active = selected?.contains(label) == true;
    final width = math.min(node.width, math.max(64.0, label.length * 7.8 + 24));
    if (x + width > node.width && x > 0) {
      x = 0;
      y += 36;
    }
    chips.add(
      DesignNode(
        {
          'id': '${node.baseId}-skill$i',
          'name': 'span.chip',
          'x': x,
          'y': y,
          'w': width,
          'h': 28.0,
          'bg': !allowsSelection
              ? 0xffbee9ff
              : active
              ? 0xff006481
              : 0xffffffff,
          'border': active ? 0xff006481 : 0xffbec8cf,
          'radius': 14.0,
          'disabled': selected == null,
        },
        [
          DesignNode({
            'id': '${node.baseId}-skilltext$i',
            'name': 'skill',
            'x': 8.0,
            'y': 7.0,
            'w': width - 16.0,
            'align': 'center',
            'h': 14.0,
            'fontSize': 12.0,
            'weight': 600,
            'color': active ? 0xffffffff : 0xff191c1d,
            'text': label,
          }),
        ],
      ),
    );
    x += width + 8;
  }
  if (chips.isEmpty) {
    chips.add(
      DesignNode({
        'id': 'no-skills',
        'name': 'text',
        'x': 0.0,
        'y': 0.0,
        'w': node.width,
        'h': 20.0,
        'fontSize': 13.0,
        'text': 'Belum ada keahlian.',
      }),
    );
  }
  return node.copy(
    values: {'h': math.max(node.height, y + 28)},
    children: chips,
  );
}

DesignNode galleryNode(
  DesignNode old,
  List<String> images, {
  bool keepPlaceholder = false,
}) {
  // Tanpa gambar: pertahankan placeholder desain tanpa penunjuk "1/3".
  if (images.isEmpty && keepPlaceholder) {
    return old.copy(
      children: old.children
          .where((c) => c.name != 'span.badge-photo')
          .toList(),
    );
  }
  return old.copy(
    values: {
      'name': 'gallery',
      'images': images,
      'action': 'gallery',
      'asset': null,
      'remoteImage': null,
    },
    children: [],
  );
}

DesignNode notificationCard(DesignNode card, JsonRow row) {
  final rid = row['id'];
  var cardHeight = card.height;
  final children = card.children.map((n) {
    if (n.name != 'div.col') return n;
    final filtered = n.children
        .where(
          (c) =>
              !(c.name == 'div.row:margin' &&
                  c.children.any((g) => g.name == 'span.tag')),
        )
        .toList();
    if (filtered.length == n.children.length) return n;
    final bottom = filtered.isEmpty
        ? 0.0
        : filtered.map((c) => c.y + c.height).reduce((a, b) => a > b ? a : b);
    final newH = bottom;
    cardHeight = cardHeight - (n.height - newH);
    return n.copy(values: {'h': newH}, children: filtered);
  }).toList();
  children.removeWhere((n) => n.name == 'div.row' && n.y > 40);
  if (row['_canRespond'] == true) {
    children.add(
      DesignNode(
        {
          'id': 'notice-actions@$rid',
          'name': 'div.row',
          'x': 68.0,
          'y': cardHeight - 16,
          'w': 260.0,
          'h': 36.0,
        },
        [
          for (var i = 0; i < 2; i++)
            DesignNode(
              {
                'id': 'notice-button$i@$rid',
                'name': 'div.btn',
                'recordId': rid,
                'recordKind': 'notification',
                'x': i * 96.0,
                'y': 0.0,
                'w': 88.0,
                'h': 32.0,
                'radius': 8.0,
                'bg': i == 0 ? 0xff006481 : 0xffffffff,
                'border': 0xffbec8cf,
              },
              [
                DesignNode({
                  'id': 'notice-label$i@$rid',
                  'name': 'text',
                  'x': 8.0,
                  'y': 8.0,
                  'w': 72.0,
                  'h': 16.0,
                  'fontSize': 13.0,
                  'align': 'center',
                  'color': i == 0 ? 0xffffffff : 0xff191c1d,
                  'text': i == 0 ? 'Terima' : 'Tolak',
                }),
              ],
            ),
        ],
      ),
    );
    return card.copy(values: {'h': cardHeight + 36}, children: children);
  }
  if (row['_requestStatus'] != null) {
    final statusY = cardHeight + 4;
    children.add(
      DesignNode({
        'id': 'notice-status@$rid',
        'name': 'text',
        'x': 68.0,
        'y': statusY,
        'w': 260.0,
        'h': 18.0,
        'fontSize': 12.0,
        'color': 0xff006481,
        'text': status(row['_requestStatus']),
      }),
    );
    return card.copy(values: {'h': statusY + 30}, children: children);
  }
  return card.copy(values: {'h': cardHeight + 8}, children: children);
}

const _filterInputFields = {
  'DIR-07': {
    '2481:9543': 'year',
    '2481:9565': 'company',
    '2481:9574': 'job_title',
  },
  'DIR-08': {
    '2481:9620': 'year',
    '2481:9644': 'company',
    '2481:9653': 'job_title',
  },
};

DesignNode bindFunctionality(AppState s, DesignNode root) {
  if (s.screen == 'AUTH-07') {
    root = root.map((n) {
      final student = n.baseId == '2481:6151', alumni = n.baseId == '2481:6163';
      if (!student && !alumni) return n;
      final active = student == (s.role == 'mahasiswa');
      return n.copy(
        values: {
          'name': 'auth-role-radio',
          'border': active ? 0xff006481 : 0xffbec8cf,
          'selected': active,
        },
        children: active
            ? [
                DesignNode({
                  'id': 'role-dot',
                  'name': 'dot',
                  'x': 5.0,
                  'y': 5.0,
                  'w': 12.0,
                  'h': 12.0,
                  'bg': 0xff006481,
                  'radius': 6.0,
                }),
              ]
            : [],
      );
    });
  }
  if (s.screen == 'AUTH-10') {
    final password = s.value('password');
    root = root.map((n) {
      final length = n.baseId == '2481:6411';
      if (!length && n.baseId != '2481:6415') return n;
      return n.copy(
        values: {
          'name': 'auth-password-rule',
          'asset': null,
          'passed': length
              ? meetsPasswordLength(password)
              : meetsPasswordComposition(password),
        },
      );
    });
  }
  if (['PRT-03', 'PRT-04'].contains(s.screen)) {
    root = withCategoryOther(s, root);
    root = appendFields(
      root,
      {
        'team': 'Tim',
        'tools': 'Tools (pisahkan dengan koma)',
        'technologies': 'Keahlian (pisahkan dengan koma)',
      },
      hints: {
        'team': 'Contoh: Kelompok 5 · 4 orang',
        'tools': 'Contoh: Figma, Flutter',
        'technologies': 'Contoh: User Research, Prototyping',
      },
    );
  }
  if (s.screen == 'ACC-03') {
    root = appendFields(root, {'skills': 'Keahlian (pisahkan dengan koma)'});
  }
  root = root.map((parent) {
    final isIksCategoryRow =
        s.screen == 'IKS-01' &&
        parent.children.any((c) => c.baseId == '2481:12669');
    if (parent.name == 'div.scrollx' ||
        s.screen == 'HOME-02' && parent.baseId == '2481:6806' ||
        s.screen == 'PRT-01' && parent.baseId == '2481:10217' ||
        isIksCategoryRow) {
      var x = 0.0;
      final chips = <DesignNode>[];
      for (final chip in parent.children) {
        final label = chip.plainText.trim().replaceAll(
          RegExp(r'\s*\(\d+\)$'),
          '',
        );
        final active = label == s.category;
        final w = (label.length * 7.2 + 28).clamp(64.0, 104.0);
        chips.add(
          chip.copy(
            values: {
              'x': x,
              'w': w,
              'bg': active ? 0xff006481 : 0xffffffff,
              'border': active ? 0xff006481 : 0xffbec8cf,
            },
            children: chip.children
                .map(
                  (c) => c.map(
                    (t) => t.text == null
                        ? t
                        : t.copy(
                            values: {
                              'text': label,
                              'x': 0.0,
                              'w': w,
                              'color': active ? 0xffffffff : 0xff3e484e,
                              'align': 'center',
                              'fontSize': 12.0,
                              'weight': active ? 600 : 500,
                            },
                          ),
                  ),
                )
                .toList(),
          ),
        );
        x += w + 8;
      }
      return parent.copy(children: chips);
    }
    return parent;
  });
  root = root.map(
    (n) => n.name == 'div.bnav'
        ? n.copy(
            children: n.children
                .map((c) => c.copy(values: {'clickable': true}))
                .toList(),
          )
        : n,
  );
  if (['DIR-07', 'DIR-08'].contains(s.screen)) {
    final all = s.skillOptions;
    final group = root.walk
        .where((n) => n.children.where((c) => c.name == 'span.chip').length > 2)
        .firstOrNull;
    if (group != null) {
      root = replaceSized(
        root,
        group.baseId,
        dynamicChips(group, all, selected: s.filterSkills),
      );
    }
    root = root.map((n) {
      final field = _filterInputFields[s.screen]?[n.baseId];
      if (field != null && s.value(field).trim().isNotEmpty) {
        return n.copy(values: {'border': 0xff006481, 'borderWidth': 2.0});
      }
      if (n.text?.startsWith('Tampilkan ') == true) {
        return n.copy(
          values: {'text': 'Tampilkan ${s.directoryResults().length} hasil'},
        );
      }
      return n;
    });
  }
  final person = s.selected['person'];
  final portfolio = s.selected['portfolio'];
  final activity = s.selected['activity'];
  final request = s.selected['mentoring'];
  final notice = s.selected['notification'];
  final noticeRequest = s.selected['notification_request'];
  final cv = (s.data['cv_documents'] ?? []).firstOrNull;
  if (s.screen == 'HOME-01') {
    final original = s.catalog['HOME-01'].find('2481:6670')!;
    final heading = original.children.first;
    final cards = <DesignNode>[heading];
    var y = heading.height + 16;
    for (final r
        in (s.data['jobs'] ?? <JsonRow>[])
            .where((r) => r['status'] == 'published')
            .take(2)) {
      final overrides = cardText('JOB-01', r, s);
      final template = s.catalog['JOB-01'].find('2481:11715')!;
      cards.add(
        template
            .map(
              (n) => n.copy(
                values: {
                  'id': '${n.baseId}@${r['id']}',
                  'recordId': r['id'],
                  'recordKind': 'job',
                  if (overrides.containsKey(n.baseId))
                    'text': overrides[n.baseId],
                },
              ),
            )
            .copy(values: {'x': 0.0, 'y': y}),
      );
      y += template.height + 16;
    }
    if (cards.length == 1) {
      cards.add(
        DesignNode({
          'id': 'home-empty',
          'name': 'empty',
          'x': 0.0,
          'y': y,
          'w': 358.0,
          'h': 80.0,
          'text': 'Belum ada lowongan terbaru.',
        }),
      );
      y += 96;
    }
    root = replaceSized(
      root,
      original.baseId,
      original.copy(values: {'h': y}, children: cards),
    );
  }
  if (s.screen == 'HOME-02') {
    final unread = (s.data['notifications'] ?? [])
        .where((r) => r['read_at'] == null)
        .length;
    root = root.map((n) {
      if (n.baseId == '2481:6810') {
        return n.copy(values: {'text': 'Belum dibaca ($unread)'});
      }
      if (n.baseId == '2481:6891') {
        return n.copy(
          values: {
            'clickable': s.notificationHasMore,
            'disabled': !s.notificationHasMore,
          },
          children: n.children
              .map(
                (c) => c.copy(
                  values: {
                    'text': s.notificationHasMore
                        ? 'Muat notifikasi lainnya'
                        : 'Semua notifikasi sudah dimuat',
                    'x': 48.0,
                    'w': 294.0,
                    'align': 'center',
                  },
                ),
              )
              .toList(),
        );
      }
      if (n.values['recordKind'] == 'notification' && n.name == 'div.notif') {
        final row = s.record('notification', n.recordId) ?? {};
        return n.copy(
          values: {
            'clickable': true,
            'bg': row['read_at'] == null ? 0xffe7f6fd : 0xffffffff,
          },
        );
      }
      if (n.values['recordKind'] == 'notification' &&
          ['2481:6829', '2481:6831'].contains(n.baseId)) {
        return n.copy(values: {'text': ''});
      }
      if (n.values['recordKind'] == 'notification' &&
          [
            '2481:6826',
            '2481:6827',
            '2481:6828',
            '2481:6830',
          ].contains(n.baseId)) {
        return n.copy(
          values: {
            'h': 0.0,
            'bg': 0x00000000,
            'border': 0x00000000,
            'radius': 0.0,
          },
        );
      }
      return n;
    });
  }
  if (s.screen == 'HOME-03') {
    final actor = s.selected['notification_actor'] ?? {};
    final actionable =
        noticeRequest?['status'] == 'pending' &&
        noticeRequest?[notice?['resource_type'] == 'connection'
                ? 'recipient_id'
                : 'mentor_id'] ==
            s.repo.uid;
    root = root.map((n) {
      final text = <String, String>{
        '2481:6967': str(actor['full_name'], 'Anggota KonekSI'),
        '2481:6969': roleCompany(actor),
        '2481:6972': noticeRequest == null
            ? str(notice?['category'], 'Notifikasi')
            : status(noticeRequest['status']),
        '2481:6978': str(notice?['body'], ''),
        '2481:6987': str(noticeRequest?['goals'], str(notice?['title'])),
        '2481:6992': noticeRequest?['proposed_start'] == null
            ? '—'
            : date(noticeRequest!['proposed_start'], time: true),
        '2481:6995': noticeRequest?['cv_storage_path'] != null
            ? 'Lampiran'
            : 'Status',
        '2481:6997':
            noticeRequest?['cv_file_name'] ??
            (noticeRequest == null
                ? 'Dibaca'
                : status(noticeRequest['status'])),
      };
      if (n.name == 'div.actionbar' && !actionable) {
        return n.copy(values: {'h': 0.0}, children: []);
      }
      return text.containsKey(n.baseId)
          ? n.copy(values: {'text': text[n.baseId]})
          : n;
    });
  }
  if (person != null && ['DIR-02', 'DIR-10'].contains(s.screen)) {
    final ids = s.screen == 'DIR-02'
        ? [
            '2481:8762',
            '2481:8764',
            '2481:8766',
            '2481:8768',
            '2481:8770',
            '2481:8772',
          ]
        : ['2481:9869', '2481:9871', '2481:9873'];

    final group = root.walk
        .where((n) => n.children.any((c) => ids.contains(c.baseId)))
        .firstOrNull;

    if (group != null) {
      root = replaceSized(
        root,
        group.baseId,
        dynamicChips(group, strings(person['skills'])),
      );
    }

    // Timeline riwayat pengalaman khusus halaman DIR-02.
    if (s.screen == 'DIR-02') {
      final timeline = root.find('2481:8784');

      if (timeline != null) {
        root = replaceSized(
          root,
          timeline.baseId,
          buildExperienceTimeline(
            timeline,
            (person['experiences'] as List? ?? [])
                .map((row) => Map<String, dynamic>.from(row as Map))
                .toList(),
          ),
        );
      }
    }

    root = root.map((n) {
      if (n.plainText == 'Connect') {
        final label = {
          'pending': 'Menunggu',
          'accepted': 'Terhubung',
        }[person['connection_status']];

        if (label != null) {
          return withText(n, label).copy(values: {'disabled': true});
        }
      }

      if (n.baseId == '2481:8734' || n.baseId == '2481:8735') {
        return n.copy(
          values: {
            'clickable': true,
            'action': 'link',
            'url': person['linkedin_url'],
          },
        );
      }

      return n;
    });
  }

  if (portfolio != null && s.screen == 'PRT-02') {
    root = fitCategoryChip(
      root,
      str(portfolio['category'], 'Lainnya'),
      chipId: '2481:10377',
      textId: '2481:10378',
      capId: '2481:10379',
      maxChip: 255,
    );
    final hero = root.find('2481:10368');
    if (hero != null) {
      root = replaceSized(
        root,
        hero.baseId,
        galleryNode(hero, strings(portfolio['_images']), keepPlaceholder: true),
      );
    }
    final group = root.walk
        .where((n) => n.children.any((c) => c.baseId == '2481:10418'))
        .firstOrNull;
    if (group != null) {
      root = replaceSized(
        root,
        group.baseId,
        dynamicChips(group, strings(portfolio['technologies'])),
      );
    }
    root = root.map((n) {
      if ([
        '2481:10390',
        '2481:10395',
        '2481:10400',
        '2481:10405',
      ].contains(n.baseId)) {
        return n.copy(
          values: {'x': 100.0, 'w': 232.0},
          children: n.children
              .map((c) => c.copy(values: {'w': 232.0}))
              .toList(),
        );
      }
      if (n.baseId == '2481:10439' && portfolio['_brief'] != null) {
        return n.copy(values: {'w': 290.0});
      }
      if (n.baseId == '2481:10424' ||
          (n.baseId == '2481:10434' && portfolio['_brief'] != null)) {
        return n.copy(
          values: {
            'clickable': true,
            'action': portfolio['_brief'] == null
                ? 'link'
                : 'sample-project-brief',
            'url': portfolio['project_url'],
          },
        );
      }
      return n;
    });
  }
  if (s.screen == 'PRT-05' && portfolio != null) {
    final values = <String, String>{
      '2481:10378': str(portfolio['category'], 'Lainnya'),
      '2481:10380':
          '${date(portfolio['started_on'])} — ${date(portfolio['finished_on'])}',
      '2481:10382': str(portfolio['title']),
      '2481:10384': str(portfolio['description']),
      '2481:10391': str(portfolio['project_role']),
      '2481:10396': str(portfolio['team']),
      '2481:10401': joined(portfolio['tools']),
      '2481:10406': portfolio['is_published'] == true
          ? 'Dipublikasikan'
          : 'Draf',
      '2481:10439': str(portfolio['project_url'], 'Belum ada tautan'),
    };
    final byText = {
      for (final e in values.entries)
        if (s.catalog['PRT-02'].find(e.key)?.text != null)
          s.catalog['PRT-02'].find(e.key)!.text!: e.value,
    };
    root = root.map(
      (n) => byText.containsKey(n.text)
          ? n.copy(values: {'text': byText[n.text]})
          : n.text?.contains('Redesain Aplikasi KonekSI') == true
          ? n.copy(
              values: {
                'text': n.text!.replaceAll(
                  'Redesain Aplikasi KonekSI',
                  str(portfolio['title']),
                ),
              },
            )
          : n,
    );
    root = fitCategoryChip(
      root,
      str(portfolio['category'], 'Lainnya'),
      chipId: '2481:10754',
      textId: '2481:10755',
      capId: '2481:10756',
      maxChip: 255,
    );
    // Lebarkan kolom nilai agar teks seperti "Dipublikasikan" tidak terpotong.
    root = root.map((n) {
      if ([
        '2481:10767',
        '2481:10772',
        '2481:10777',
        '2481:10782',
      ].contains(n.baseId)) {
        return n.copy(
          values: {'x': 100.0, 'w': 232.0},
          children: n.children
              .map((c) => c.copy(values: {'w': 232.0}))
              .toList(),
        );
      }
      return n;
    });
    final hero = root.find('2481:10745');
    if (hero != null) {
      root = replaceSized(
        root,
        hero.baseId,
        galleryNode(hero, strings(portfolio['_images']), keepPlaceholder: true),
      );
    }
    final group = root.walk
        .where((n) => n.children.any((c) => c.baseId == '2481:10795'))
        .firstOrNull;
    if (group != null) {
      root = replaceSized(
        root,
        group.baseId,
        dynamicChips(group, strings(portfolio['technologies'])),
      );
    }
  }
  if (activity != null && s.screen == 'IKS-02') {
    final images = strings(activity['_images'])
        .where((s) => s.isNotEmpty)
        .toList();
    final related = (activity['activity_links'] as List? ?? [])
        .whereType<Map>()
        .where((item) => str(item['url'], '').trim().isNotEmpty)
        .firstOrNull;
    final hero = root.find('2481:12846');
    if (hero != null) {
      root = replaceSized(root, hero.baseId, galleryNode(hero, images));
    }
    final linkCard = root.find('2481:12900');
    if (linkCard != null) {
      root = related == null
          ? replaceSized(
              root,
              linkCard.baseId,
              linkCard.copy(values: {'h': 0.0}, children: []),
            )
          : root.map(
              (n) => switch (n.baseId) {
                '2481:12900' => n.copy(
                  values: {'action': 'link', 'url': related['url']},
                ),
                '2481:12908' => n.copy(
                  values: {'text': str(related['title'], 'Link terkait')},
                ),
                _ => n,
              },
            );
    }
    final doc = root.find('2481:12885');
    if (doc != null) {
      final thumbs = DesignNode({
        'id': 'activity-thumbnails',
        'name': 'thumbnails',
        'x': 0.0,
        'y': 38.0,
        'w': 358.0,
        'h': 96.0,
        'images': images,
        'action': 'gallery',
      });
      root = replaceSized(
        root,
        doc.baseId,
        doc.copy(
          values: {'h': images.isEmpty ? 22.0 : doc.height},
          children: [
            ...doc.children.where((n) => n.y < 30),
            if (images.isNotEmpty) thumbs,
          ],
        ),
      );
    }
  }
  // Perubahan 15 Des: "Cari Mentor" tanpa filter kategori (UI/UX, Data, dst.)
  // dan tanpa tombol filter. Yang dipakai hanya pencarian nama/bidang.
  if (s.screen == 'MEN-01') {
    final chips = root.find('2481:10946');
    if (chips != null) {
      root = replaceSized(
        root,
        chips.baseId,
        chips.copy(values: {'h': 0.0, 'opacity': 0.0}, children: []),
      );
    }
    root = root.map(
      (n) => n.baseId == '2481:10928'
          ? n.copy(
              children: n.children
                  .where((c) => c.baseId != '2481:10935')
                  .map(
                    (c) => c.baseId == '2481:10929'
                        ? c.copy(values: {'w': n.width})
                        : c,
                  )
                  .toList(),
            )
          : n,
    );
  }
  // Perubahan 15 Des: lebar chip bidang mentor mengikuti panjang teksnya
  // (sebelumnya ikut lebar tetap Figma sehingga teks terpotong).
  if (s.screen == 'MEN-01') {
    root = root.map((n) {
      if (n.baseId != '2481:10966' || n.recordId == null) return n;
      final mentor = s.record('mentor', n.recordId) ?? {};
      return mentoringTopicRow(
        n,
        strings(mentor['topics']),
        recordId: n.recordId,
        recordKind: 'mentor',
      );
    });
  }
  if (s.screen == 'MEN-02' && s.selected['mentor'] != null) {
    final row = root.find('2481:11110');
    if (row != null) {
      root = replaceSized(
        root,
        row.baseId,
        mentoringTopicRow(row, strings(s.selected['mentor']!['topics'])),
      );
    }
  }
  // Perubahan 15 Des: jumlah di chip "Semua (n)" mengikuti data asli.
  if (s.screen == 'MEN-04') {
    final total = (s.data['mentoring_requests'] ?? []).length;
    root = root.map(
      (n) => n.baseId == '2481:11289'
          ? n.copy(values: {'text': 'Semua ($total)'})
          : n,
    );
  }
  if (s.screen == 'JOB-05') {
    final total = (s.data['referral_requests'] ?? []).length;
    root = root.map(
      (n) => n.baseId == '2481:12206'
          ? n.copy(values: {'text': 'Semua ($total)'})
          : n,
    );
  }
  if (s.screen == 'MEN-02') {
    root = root.map(
      (n) => n.baseId == '2481:11144' && s.value('cv_file_name').isNotEmpty
          ? withText(n, s.value('cv_file_name'))
          : n,
    );
    final slots = s.data['mentor_slots'] ?? <JsonRow>[];
    final row = root.find('2481:11174');
    if (row != null) {
      // Perubahan 15 Des: chip jadwal selalu berlabel (bukan tombol kosong),
      // ditambah chip "Usulkan waktu lain" agar mahasiswa bebas memilih
      // jadwal yang diharapkan. Jadwal akhir tetap disetujui alumni.
      String label(dynamic v) {
        final d = DateTime.tryParse(v?.toString() ?? '');
        return d == null
            ? 'Jadwal'
            : DateFormat('EEE, d MMM · HH.mm', 'id_ID').format(d.toLocal());
      }

      final proposed = s.value('proposed_start');
      final options = <({String id, String text})>[
        for (final slot in slots)
          (id: str(slot['id']), text: label(slot['starts_at'])),
        (
          id: 'usulan',
          text: s.value('slot_id') == 'usulan' && proposed.isNotEmpty
              ? 'Usulan: ${label(proposed)}'
              : '+ Usulkan waktu lain',
        ),
      ];
      var x = 0.0;
      final chips = <DesignNode>[];
      for (var i = 0; i < options.length; i++) {
        final o = options[i];
        final active = s.value('slot_id') == o.id;
        final w = math.max(120.0, o.text.length * 7.0 + 32);
        chips.add(
          DesignNode(
            {
              'id': 'slot-$i',
              'name': 'span.chip',
              'slotId': o.id,
              'x': x,
              'y': 0.0,
              'w': w,
              'h': 36.0,
              'radius': 18.0,
              'bg': active ? 0xff006481 : 0xffffffff,
              'border': active ? 0xff006481 : 0xffbec8cf,
            },
            [
              DesignNode({
                'id': 'slot-label$i',
                'name': 'text',
                'x': 12.0,
                'y': 10.0,
                'w': w - 24,
                'h': 16.0,
                'text': o.text,
                'fontSize': 12.0,
                'weight': 600,
                'align': 'center',
                'color': active ? 0xffffffff : 0xff191c1d,
              }),
            ],
          ),
        );
        x += w + 8;
      }
      root = replaceSized(
        root,
        row.baseId,
        row.copy(values: {'name': 'div.scrollx'}, children: chips),
      );
    }
  }
  if (request != null && s.screen == 'MEN-05') {
    root = root.map(
      (n) => n.baseId == '2481:11517'
          ? n.copy(
              values: {'name': 'request-timeline', 'request': request},
              children: [],
            )
          : n,
    );
    final current = request['status'];
    final isMentor = request['mentor_id'] == s.repo.uid;
    final mentorActive = ['pending', 'accepted'].contains(current);
    final actionbar = root.children
        .where((n) => n.name == 'div.actionbar')
        .firstOrNull;
    if (actionbar != null) {
      // Perubahan 15 Des: sebelum sesi berakhir mentor melihat
      // "Batalkan sesi"; setelah lewat waktunya berganti "Selesaikan".
      final sessionEnd = DateTime.tryParse('${request['confirmed_end'] ?? ''}');
      final sessionOver =
          sessionEnd != null && !sessionEnd.isAfter(DateTime.now());
      final labels = isMentor && current == 'pending'
          ? ['Tolak', 'Terima']
          : isMentor && current == 'accepted'
          ? sessionOver
                ? ['Atur pertemuan', 'Selesaikan']
                : ['Batalkan sesi', 'Atur pertemuan']
          : ['Batalkan', 'Gabung Sesi'];
      final disabled = [
        !['pending', 'accepted'].contains(current),
        current != 'accepted' || request['meeting_url'] == null,
      ];
      root = replaceSized(
        root,
        actionbar.baseId,
        actionbar.copy(
          children: [
            for (var i = 0; i < actionbar.children.length; i++)
              withText(actionbar.children[i], labels[i]).copy(
                values: {
                  // Perubahan 15 Des: tombol mentor nonaktif setelah sesi
                  // ditolak/dibatalkan/selesai.
                  'disabled': isMentor ? !mentorActive : disabled[i],
                  if (isMentor ? !mentorActive : disabled[i]) 'opacity': 0.45,
                },
              ),
          ],
        ),
      );
    }
    root = root.map((n) {
      if (n.baseId == '2481:11549') {
        return n.copy(
          values: {
            'text': request['responded_at'] == null
                ? 'Belum ditanggapi'
                : date(request['responded_at'], time: true),
          },
        );
      }
      if (n.baseId == '2481:11578') {
        return n.copy(
          values: {
            'text': current == 'completed'
                ? date(request['responded_at'], time: true)
                : '—',
          },
        );
      }
      return n;
    });
  }
  final referral = s.selected['referral'];
  if (s.screen == 'JOB-06' &&
      referral != null &&
      referral['alumni_id'] == s.repo.uid &&
      ['pending', 'in_review'].contains(referral['status'])) {
    final content = root.children
        .where((n) => n.name == 'div.content')
        .firstOrNull;
    if (content != null) {
      final y = content.height;
      final actions = <DesignNode>[];
      final labels = referral['status'] == 'pending'
          ? ['Tinjau', 'Tolak']
          : ['Referensikan', 'Tolak'];
      for (var i = 0; i < labels.length; i++) {
        actions.add(
          DesignNode(
            {
              'id': 'referral-action$i',
              'name': 'div.btn',
              'x': 16.0 + i * 185,
              'y': y,
              'w': 173.0,
              'h': 48.0,
              'bg': i == 0 ? 0xff006481 : 0xffffffff,
              'border': 0xffbec8cf,
              'radius': 8.0,
            },
            [
              DesignNode({
                'id': 'referral-action-label$i',
                'name': 'label',
                'x': 8.0,
                'y': 15.0,
                'w': 157.0,
                'h': 18.0,
                'text': labels[i],
                'align': 'center',
                'fontSize': 14.0,
                'color': i == 0 ? 0xffffffff : 0xff191c1d,
              }),
            ],
          ),
        );
      }
      root = replaceSized(
        root,
        content.baseId,
        content.copy(
          values: {'h': y + 64},
          children: [...content.children, ...actions],
        ),
      );
    }
  }
  for (final bucket in ['portfolio-files', 'activity-photos']) {
    if (bucket == 'portfolio-files' &&
            !['PRT-03', 'PRT-04'].contains(s.screen) ||
        bucket == 'activity-photos' && s.screen != 'IKS-03') {
      continue;
    }
    final files = s.draftUploads[bucket] ?? <JsonRow>[];
    final upload = root.walk.where((n) => n.name == 'div.upload').firstOrNull;
    if (upload == null) continue;
    if (files.isNotEmpty) {
      root = replaceSized(
        root,
        upload.baseId,
        upload.copy(
          values: {'name': 'upload-preview', 'files': files, 'clickable': true},
          children: [],
        ),
      );
    }
  }
  if (s.screen == 'JOB-03' && cv != null) {
    root = root.map(
      (n) => n.baseId == '2481:12076'
          ? n.copy(values: {'text': str(cv['file_name'])})
          : n,
    );
  }
  if (s.screen == 'ACC-03') {
    root = root.map(
      (n) => n.baseId == '2481:7387'
          ? n.copy(values: {'text': initials(s.me['full_name'])})
          : n.baseId == '2481:7433'
          ? n.copy(values: {'text': '${s.value('bio').length}/200 karakter'})
          : n,
    );
  }
  if (s.screen == 'HOME-03' && noticeRequest?['cv_storage_path'] != null) {
    root = root.map(
      (n) => n.baseId == '2481:6997'
          ? n.copy(
              values: {
                'clickable': true,
                'action': 'cv-link',
                'storagePath': noticeRequest!['cv_storage_path'],
                'fileName': noticeRequest['cv_file_name'],
                'color': 0xff006481,
              },
            )
          : n,
    );
  }
  if (s.screen == 'JOB-06' &&
      s.selected['referral']?['cv_storage_path'] != null) {
    root = root.map(
      (n) => n.baseId == '2481:12371'
          ? n.copy(
              values: {
                'clickable': true,
                'action': 'cv-link',
                'storagePath': s.selected['referral']!['cv_storage_path'],
                'fileName': s.selected['referral']?['cv_file_name'],
                'color': 0xff006481,
              },
            )
          : n,
    );
  }
  if (s.screen == 'ACC-01' || s.screen == 'HOME-01') {
    root = root.map((n) {
      if (!s.emailVerified && n.baseId == '2481:7085') {
        return n.copy(values: {'bg': 0xfff1f0e7});
      }
      if (!s.emailVerified && n.baseId == '2481:7086') {
        return n.copy(values: {'asset': null, 'text': '!', 'align': 'center'});
      }
      if (n.name != 'div.progress') return n;
      return n.copy(
        children: [
          for (final child in n.children)
            child.copy(values: {'w': n.width * s.profileCompletion / 100}),
        ],
      );
    });
  }
  if (s.screen.startsWith('ACC-') || s.screen == 'HOME-01') {
    root = root.map(
      (n) => ['NP', 'BS'].contains(n.text)
          ? n.copy(values: {'text': initials(s.me['full_name'])})
          : n,
    );
  }
  if (s.screen.startsWith('ACC-') || s.screen == 'HOME-01') {
    root = root.map(
      (n) => n.name == 'div.avatar' && s.me['_image'] != null
          ? n.copy(values: {'remoteImage': s.me['_image']}, children: [])
          : n,
    );
  }
  if (s.screen == 'AUTH-11') {
    final email = s.verificationEmail;
    root = root.map(
      (n) => n.baseId == '2481:6475'
          ? n.copy(
              values: {
                'text': email.isEmpty
                    ? 'Klik tautan verifikasi di email pendaftaranmu. Setelah berhasil, kamu akan masuk ke Beranda.'
                    : 'Email verifikasi dikirim ke $email. Klik tautan di email untuk masuk ke Beranda.',
              },
            )
          : n,
    );
  }
  if (s.screen.startsWith('AUTH-')) {
    root = root.map(
      (n) => n.text?.contains('nadia.putri@example.com') == true
          ? n.copy(
              values: {
                'text': n.text!.replaceAll(
                  'nadia.putri@example.com',
                  s.value(
                    'email',
                    on: s.screen == 'AUTH-06' ? 'AUTH-05' : 'AUTH-10',
                  ),
                ),
              },
            )
          : n,
    );
  }
  final successTexts = <String, String>{};
  if (s.screen == 'MEN-03' && request != null) {
    final mentor = s.selected['mentor'] ?? {};
    successTexts.addAll({
      '2481:11217':
          '${str(mentor['full_name'], 'Mentor')} akan meninjau pengajuanmu. Kamu akan mendapat notifikasi saat ada respons.',
      '2481:11224': str(mentor['full_name']),
      '2481:11229': str(request['goals']),
      '2481:11234': date(request['proposed_start'], time: true),
      '2481:11245': status(request['status']),
    });
  }
  if (s.screen == 'JOB-04') {
    final job = s.selected['job'] ?? {}, ref = s.selected['referral'] ?? {};
    successTexts.addAll({
      '2481:12134':
          '${str(job['referrer_name'], 'Pemberi referral')} akan meninjau profilmu. Pantau status di Pengajuan Saya.',
      '2481:12141': str(job['title']),
      '2481:12146': str(job['company']),
      '2481:12151': date(ref['created_at'] ?? DateTime.now().toIso8601String()),
      '2481:12162': status(ref['status'] ?? 'pending'),
    });
  }
  if (s.screen == 'PRT-01') {
    final owner = s.selected['portfolio_owner'];
    final own = owner == null || owner['id'] == s.repo.uid;
    root = root.map(
      (n) => !own && ['2481:10207', '2481:10283'].contains(n.baseId)
          ? n.copy(values: {'disabled': true, 'opacity': 0.0}, children: [])
          : n.baseId == '2481:10219'
          ? n.copy(
              values: {
                'text': 'Semua (${(s.data['portfolios'] ?? []).length})',
              },
            )
          : n,
    );
  }
  root = root.map(
    (n) => successTexts.containsKey(n.baseId)
        ? n.copy(values: {'text': successTexts[n.baseId]})
        : n,
  );
  return root;
}

// Perubahan 15 Des: baris chip bidang mentor dengan lebar sesuai teks.
// Jika melebihi lebar kartu, baris bisa digeser ke samping.
DesignNode mentoringTopicRow(
  DesignNode row,
  List<String> topics, {
  String? recordId,
  String? recordKind,
}) {
  var x = 0.0;
  final chips = <DesignNode>[];
  for (var i = 0; i < topics.length; i++) {
    final text = topics[i].trim();
    if (text.isEmpty) continue;
    final w = text.length * 7.2 + 26;
    chips.add(
      DesignNode(
        {
          'id': '${row.baseId}-topic$i${recordId == null ? '' : '@$recordId'}',
          'name': 'span.chip',
          'x': x,
          'y': 0.0,
          'w': w,
          'h': row.height,
          'bg': 0xffbee9ff,
          'radius': 999.0,
          'recordId': ?recordId,
          'recordKind': ?recordKind,
          if (recordId == null) 'disabled': true,
        },
        [
          DesignNode({
            'id':
                '${row.baseId}-topictext$i${recordId == null ? '' : '@$recordId'}',
            'name': 'text',
            'x': 12.0,
            'y': (row.height - 14) / 2,
            'w': w - 24,
            'h': 14.0,
            'fontSize': 12.0,
            'weight': 600,
            'lineHeight': 14.0,
            'text': text,
            'recordId': ?recordId,
            'recordKind': ?recordKind,
          }),
        ],
      ),
    );
    x += w + 8;
  }
  return row.copy(values: {'name': 'div.scrollx'}, children: chips);
}
