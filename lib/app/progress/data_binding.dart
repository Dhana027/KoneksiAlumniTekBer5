import 'dart:math' as math;

import 'package:flutter/painting.dart' as painting;
import 'package:intl/intl.dart';

import '../../core/services/progress_repository.dart';
import '../../core/figma/design_node.dart';
import 'app_state.dart';
import 'form_bindings.dart';
import 'experience_timeline_builder.dart';
part 'interaction_binding.dart';
part 'directory_binding.dart';

String str(dynamic v, [String fallback = '—']) =>
    v == null || v.toString().isEmpty ? fallback : v.toString();
String initials(dynamic name) => str(name, '?')
    .split(RegExp(r'\s+'))
    .take(2)
    .map((s) => s.isEmpty ? '' : s[0])
    .join()
    .toUpperCase();

/// Memotong teks satu baris dengan tanda … agar muat di kotak berlebar tetap.
String fitText(String text, double width, double charWidth) {
  final max = (width / charWidth).floor();
  if (max < 2 || text.length <= max) return text;
  return '${text.substring(0, max - 1).trimRight()}…';
}

/// Perkiraan jumlah baris teks setelah dibungkus per kata pada lebar tertentu.
int wrapLines(String text, double width, double charWidth) {
  final max = math.max(1, (width / charWidth).floor());
  var lines = 0;
  for (final paragraph in text.split('\n')) {
    var used = 0;
    var count = 1;
    for (final word in paragraph.split(' ')) {
      if (used == 0) {
        used = word.length;
      } else if (used + 1 + word.length <= max) {
        used += 1 + word.length;
      } else {
        count++;
        used = word.length;
      }
      while (used > max) {
        count++;
        used -= max;
      }
    }
    lines += count;
  }
  return math.max(1, lines);
}

/// Teks dan lebar tag lokasi + tipe pada kartu lowongan (JOB-01).
class JobTags {
  final String location;
  final String type;
  final double locationWidth;
  final double typeWidth;
  const JobTags(this.location, this.type, this.locationWidth, this.typeWidth);
}

JobTags jobTags(JsonRow r) {
  const charWidth = 6.3;
  final type = str(r['employment_type']).replaceAll('_', ' ');
  final typeWidth = (type.length * charWidth + 16).ceilToDouble();
  final location = fitText(
    '${str(r['location'])} · ${str(r['workplace'])}',
    324 - 8 - typeWidth - 16,
    charWidth,
  );
  return JobTags(
    location,
    type,
    (location.length * charWidth + 16).ceilToDouble(),
    typeWidth,
  );
}

class _JobList {
  final String card, col, ul;
  final List<String> items;
  const _JobList(this.card, this.col, this.ul, this.items);
}

/// Detail lowongan (JOB-02): tinggi kotak mengikuti panjang data asli, lalu
/// kartu di bawahnya digeser. Kartu daftar yang kosong disembunyikan.
DesignNode reflowJobDetail(DesignNode root, JsonRow j) {
  const bodyLine = 21.0, itemLine = 21.7, itemWidth = 288.0, charWidth = 8.0;
  final lists = [
    _JobList(
      '2481:11917',
      '2481:11918',
      '2481:11931',
      strings(j['responsibilities']).where((e) => e.trim().isNotEmpty).toList(),
    ),
    _JobList(
      '2481:11941',
      '2481:11942',
      '2481:11951',
      strings(j['qualifications']).where((e) => e.trim().isNotEmpty).toList(),
    ),
    _JobList(
      '2481:11961',
      '2481:11962',
      '2481:11970',
      strings(j['benefits']).where((e) => e.trim().isNotEmpty).toList(),
    ),
  ];
  final descriptionHeight =
      wrapLines(str(j['description'], ''), 324, charWidth) * bodyLine;
  final heights = <String, double>{
    '2481:11915': descriptionHeight,
    '2481:11916': descriptionHeight,
    '2481:11903': 30.01 + descriptionHeight,
  };
  final cardHeights = <String, double>{'2481:11902': 64.01 + descriptionHeight};
  final hidden = <String>{};
  final listItems = <String, List<String>>{};
  final rowHeights = <String, List<double>>{};
  for (final l in lists) {
    if (l.items.isEmpty) {
      hidden.add(l.card);
      continue;
    }
    final rows = [
      for (final item in l.items)
        wrapLines(item, itemWidth, charWidth) * itemLine,
    ];
    final ulHeight =
        rows.fold<double>(0, (a, b) => a + b) + 4 * (rows.length - 1);
    listItems[l.ul] = l.items;
    rowHeights[l.ul] = rows;
    heights[l.ul] = ulHeight;
    heights[l.col] = 30 + ulHeight;
    cardHeights[l.card] = 64 + ulHeight;
  }
  return root.map((node) {
    if (node.baseId == '2481:11854') {
      var shift = 0.0;
      final kept = <DesignNode>[];
      for (final card in node.children) {
        if (hidden.contains(card.baseId)) {
          shift -= card.height + 16;
          continue;
        }
        final newHeight = cardHeights[card.baseId] ?? card.height;
        kept.add(card.copy(values: {'y': card.y + shift, 'h': newHeight}));
        shift += newHeight - card.height;
      }
      return node.copy(values: {'h': node.height + shift}, children: kept);
    }
    final items = listItems[node.baseId];
    if (items != null && node.children.length > 1) {
      final template = node.children[1];
      final rows = rowHeights[node.baseId]!;
      var y = 0.0;
      final rebuilt = <DesignNode>[];
      for (var i = 0; i < items.length; i++) {
        final text = template.children.first;
        rebuilt.add(
          template.copy(
            values: {'id': '${template.baseId}@$i', 'y': y, 'h': rows[i]},
            children: [
              text.copy(
                values: {
                  'id': '${text.baseId}@$i',
                  'text': items[i],
                  'y': 0.0,
                  'w': itemWidth,
                  'h': rows[i],
                },
              ),
              ...template.children
                  .skip(1)
                  .map((c) => c.copy(values: {'id': '${c.baseId}@$i'})),
            ],
          ),
        );
        y += rows[i] + 4;
      }
      return node.copy(values: {'h': heights[node.baseId]}, children: rebuilt);
    }
    final h = heights[node.baseId];
    return h == null ? node : node.copy(values: {'h': h});
  });
}

String date(dynamic value, {bool time = false}) {
  final d = DateTime.tryParse(value?.toString() ?? '');
  return d == null
      ? 'Belum dijadwalkan'
      : DateFormat(
          time ? 'd MMM y · HH:mm' : 'd MMM y',
          'id_ID',
        ).format(d.toLocal());
}

String fileDetails(JsonRow cv) {
  final size = cv['file_size'] as num?;
  final created = cv['created_at'];
  return [
    if (size != null && size > 0)
      size < 1024
          ? '$size byte'
          : size < 1048576
          ? '${(size / 1024).toStringAsFixed(1)} KB'
          : '${(size / 1048576).toStringAsFixed(1)} MB',
    if (created != null) date(created),
  ].join(' · ');
}

String status(dynamic v) => statuses[v] ?? str(v);
String directoryYearLabel(JsonRow person) {
  final type = person['account_type'] == 'mahasiswa' ? 'Mahasiswa' : 'Alumni';
  final entry = str(person['entry_year'], '');
  final graduation = str(person['graduation_year'], '');
  if (entry.isNotEmpty) return '$type · Angkatan $entry';
  if (graduation.isNotEmpty) return '$type · Lulus $graduation';
  return type;
}

String roleCompany(JsonRow r) => [
  r['job_title'],
  r['company'],
].where((v) => v != null && v.toString().isNotEmpty).join(' · ');
List<String> strings(dynamic v) =>
    (v as List? ?? []).map((e) => e.toString()).toList();
String at(List<String> a, int i) => i < a.length ? a[i] : '';

/// Menggabungkan daftar menjadi teks berpemisah koma, atau [fallback] bila kosong.
String joined(dynamic v, [String fallback = '—']) {
  final items = strings(v).where((e) => e.trim().isNotEmpty).toList();
  return items.isEmpty ? fallback : items.join(', ');
}

const portfolioPickerOptions = ['UI/UX', 'Web Dev', 'Data', 'Lainnya'];

const portfolioCategories = [
  'UI/UX',
  'Web Dev',
  'Mobile Dev',
  'Data',
  'Lainnya',
];

/// Menyesuaikan baris portofolio lama agar tetap tampil benar.
///
/// Sebelum kolom `category` ada, kategori disimpan sebagai elemen pertama
/// `technologies`. Hanya baris yang belum punya kunci `category` sama sekali
/// (database belum dimigrasi) yang dipisah ulang; baris baru tidak diubah,
/// sehingga keahlian bernama sama dengan kategori tidak ikut terhapus.
void normalizePortfolio(Map<String, dynamic> row) {
  final tech = strings(row['technologies']);
  if (!row.containsKey('category') &&
      tech.isNotEmpty &&
      portfolioCategories.contains(tech.first)) {
    row['category'] = tech.first;
    row['technologies'] = tech.skip(1).toList();
  }
  row['category'] = str(row['category'], 'Lainnya');
  row['technologies'] = strings(row['technologies']);
  row['tools'] = strings(row['tools']);
}

class ListBinding {
  final String key, kind, source, template;
  final List<String> cards;
  const ListBinding(
    this.key,
    this.kind,
    this.source,
    this.template,
    this.cards,
  );
}

const lists = {
  'HOME-02': ListBinding(
    'notifications',
    'notification',
    'HOME-02',
    '2481:6811',
    ['2481:6811', '2481:6832', '2481:6848', '2481:6858', '2481:6870'],
  ),
  'DIR-01': ListBinding('directory', 'person', 'DIR-01', '2481:8522', [
    '2481:8522',
    '2481:8549',
    '2481:8576',
    '2481:8601',
  ]),
  'DIR-03': ListBinding('directory', 'person', 'DIR-03', '2481:8999', [
    '2481:8999',
    '2481:9017',
    '2481:9035',
  ]),
  'PRT-01': ListBinding('portfolios', 'portfolio', 'PRT-01', '2481:10224', [
    '2481:10224',
    '2481:10243',
    '2481:10262',
  ]),
  'MEN-01': ListBinding('mentors', 'mentor', 'MEN-01', '2481:10955', [
    '2481:10955',
    '2481:10981',
    '2481:11007',
  ]),
  'MEN-04': ListBinding(
    'mentoring_requests',
    'mentoring',
    'MEN-04',
    '2481:11296',
    ['2481:11296', '2481:11327', '2481:11356', '2481:11384'],
  ),
  'JOB-01': ListBinding('jobs', 'job', 'JOB-01', '2481:11715', [
    '2481:11715',
    '2481:11737',
    '2481:11755',
  ]),
  'JOB-05': ListBinding(
    'referral_requests',
    'referral',
    'JOB-05',
    '2481:12213',
    ['2481:12213', '2481:12231', '2481:12247', '2481:12263'],
  ),
  'IKS-01': ListBinding('activities', 'activity', 'IKS-01', '2481:12685', [
    '2481:12685',
    '2481:12716',
    '2481:12747',
  ]),
};

Map<String, String> cardText(String key, JsonRow r, AppState s) {
  final skills = strings(r['skills']);
  final topics = strings(r['topics']);
  switch (key) {
    case 'HOME-02':
      return {
        '2481:6821': str(r['title']),
        '2481:6823': date(r['created_at']),
        '2481:6825': str(r['body']),
      };
    case 'DIR-01':
      return {
        '2481:8528': str(r['full_name']),
        '2481:8530': str(r['job_title']).toUpperCase(),
        '2481:8532': 'Angk. ’${str(r['entry_year']).split('').skip(2).join()}',
        '2481:8535': at(skills, 0),
        '2481:8537': at(skills, 1),
        '2481:8539': at(skills, 2),
        '2481:8541': skills.length > 3 ? '+${skills.length - 3}' : '',
      };
    case 'DIR-03':
      return {
        '2481:9003': initials(r['full_name']),
        '2481:9006': str(r['full_name']),
        '2481:9008': roleCompany(r),
        '2481:9010': directoryYearLabel(r),
        '2481:9012': skills.join(' · '),
      };
    case 'MEN-01':
      return {
        '2481:10961': str(r['full_name']),
        '2481:10963': str(r['headline']),
        '2481:10965': str(r['description']),
        '2481:10968': at(topics, 0),
        '2481:10970': at(topics, 1),
        '2481:10972': at(topics, 2),
      };
    case 'PRT-01':
      return {
        '2481:10233': str(r['title']),
        '2481:10238': str(r['category'], 'Lainnya'),
        '2481:10240': str(r['started_on'], '').split('-').first,
        '2481:10242': str(r['description']),
      };
    case 'JOB-01':
      final tags = jobTags(r);
      return {
        '2481:11721': fitText(str(r['title']), 232, 8.6),
        '2481:11723': fitText(str(r['company']), 232, 7.4),
        '2481:11728': tags.location,
        '2481:11730': tags.type,
        '2481:11734': 'Referral dari jaringan alumni SI ITS',
      };
    case 'IKS-01':
      return {
        '2481:12689':
            const {
              'seminar': 'Seminar',
              'workshop': 'Workshop',
              'career': 'Career',
            }[r['category']] ??
            str(r['category']),
        '2481:12691':
            '${math.max((r['activity_photos'] as List? ?? []).length, (r['_images'] as List? ?? []).length)} foto',
        '2481:12694': str(r['title']),
        '2481:12708': date(r['starts_at']),
        '2481:12713': str(r['location']),
        '2481:12715': str(r['description']),
      };
    case 'MEN-04':
      final mentor = s.record('mentor', r['mentor_id']) ?? {};
      // Perubahan 15 Des: alumni melihat nama mahasiswa yang mengajukan.
      final asMentor = r['mentor_id'] == s.repo.uid;
      return {
        '2481:11302': asMentor
            ? 'Dari: ${str(r['student_name'], 'Mahasiswa')}'
            : str(r['mentor_name'], str(mentor['full_name'], 'Mentor alumni')),
        '2481:11304': str(r['goals']),
        '2481:11311': status(r['status']),
        '2481:11325': date(
          r['confirmed_start'] ?? r['proposed_start'],
          time: true,
        ),
      };
    case 'JOB-05':
      final j = Map<String, dynamic>.from(
        r['jobs'] as Map? ?? s.record('job', r['job_id']) ?? {},
      );
      return {
        '2481:12217': fitText(str(j['title']), 216, 8.3),
        '2481:12224': status(r['status']),
        '2481:12226': fitText(str(j['company']), 332, 7.4),
        '2481:12229': 'Diajukan ${date(r['created_at'])}',
      };
    default:
      return {};
  }
}

DesignNode bindScreen(AppState s, DesignNode root) {
  var binding = lists[s.screen];
  if (['DIR-04', 'DIR-05', 'DIR-06', 'DIR-09'].contains(s.screen)) {
    final content = root.children
        .where((n) => n.name == 'div.content')
        .firstOrNull;
    binding = ListBinding(
      'directory',
      'person',
      'DIR-03',
      '2481:8999',
      content?.children
              .where((n) => n.name == 'div.card')
              .map((n) => n.baseId)
              .toList() ??
          [],
    );
  }
  if (binding != null) {
    var rows = s.data[binding.key] ?? <JsonRow>[];
    if (binding.key == 'directory') {
      rows = s.directoryResults();
    } else {
      final q = s.value('keyword').toLowerCase();
      if (q.isNotEmpty) {
        rows = rows
            .where((r) => r.values.join(' ').toLowerCase().contains(q))
            .toList();
      }
      if (s.category != 'Semua' && binding.key != 'notifications') {
        final cat = s.category.toLowerCase();
        rows = rows
            .where(
              (r) => cat == 'remote'
                  ? r['workplace'] == 'remote'
                  : cat == 'full-time'
                  ? r['employment_type'] == 'full_time'
                  : cat == 'internship'
                  ? r['employment_type'] == 'internship'
                  : cat == 'menunggu'
                  ? r['status'] == 'pending'
                  : cat == 'diterima'
                  ? r['status'] == 'accepted'
                  : cat == 'selesai'
                  ? r['status'] == 'completed'
                  : cat == 'ditinjau'
                  ? r['status'] == 'in_review'
                  : cat == 'direferensikan'
                  ? r['status'] == 'approved'
                  : cat == 'proyek'
                  ? !RegExp(r'ui|ux|desain|design|figma')
                        .hasMatch(r.values.join(' ').toLowerCase())
                  : cat == 'desain'
                  ? RegExp(r'ui|ux|desain|design|figma')
                        .hasMatch(r.values.join(' ').toLowerCase())
                  : r.values.join(' ').toLowerCase().contains(cat),
            )
            .toList();
      }
    }
    if (binding.key == 'activities') {
      final tr = s.activityTimeRange;
      if (tr != 'Semua') {
        rows = rows.where((r) {
          final raw = r['starts_at']?.toString();
          final dt = raw == null ? null : DateTime.tryParse(raw)?.toLocal();
          final h = dt?.hour;
          if (h == null) return false;
          return switch (tr) {
            'Pagi (06:00-10:59)' => h >= 6 && h <= 10,
            'Siang (11:00-14:59)' => h >= 11 && h <= 14,
            'Sore (15:00-17:59)' => h >= 15 && h <= 17,
            'Malam (18:00-21:59)' => h >= 18 && h <= 21,
            _ => true,
          };
        }).toList();
      }
      final loc = s.activityLocation;
      if (loc != 'Semua' && loc.isNotEmpty) {
        rows = rows
            .where((r) => (r['location'] ?? '').toString() == loc)
            .toList();
      }
    }
    if (binding.key == 'notifications' && s.category == 'Belum dibaca') {
      rows = rows.where((r) => r['read_at'] == null).toList();
    }
    final count = rows.length;
    if (s.screen == 'DIR-01') {
      rows = rows.skip((s.page - 1) * 4).take(4).toList();
    }
    final b = binding;
    final template = s.catalog[b.source].find(b.template)!;
    root = root.map((parent) {
      final old = parent.children
          .where((c) => b.cards.contains(c.baseId))
          .toList();
      if (old.isEmpty) return parent;
      final start = old.first.y;
      final end = old.last.y + old.last.height;
      var y = start;
      final replacements = <DesignNode>[];
      for (final r in rows) {
        final text = cardText(b.source, r, s);
        final rid = str(r['id'] ?? r['user_id']);
        var card = template
            .map((n) {
              final patch = <String, dynamic>{
                'id': '${n.baseId}@$rid',
                'recordId': rid,
                'recordKind': b.kind,
              };
              if (text.containsKey(n.baseId)) patch['text'] = text[n.baseId];
              if (['2481:10232', '2481:10233'].contains(n.baseId)) {
                patch['w'] = 308.0;
              }
              if (n.baseId == '2481:10237') patch['w'] = 94.0;
              if (n.baseId == '2481:10238') patch['w'] = 78.0;
              if (n.baseId == '2481:10239') patch['x'] = 102.0;
              if (n.baseId == '2481:10240') patch['w'] = 58.0;
              if (b.source == 'JOB-01') {
                final tags = jobTags(r);
                if (n.baseId == '2481:11727') patch['w'] = tags.locationWidth;
                if (n.baseId == '2481:11728') {
                  patch['w'] = tags.locationWidth - 16;
                }
                if (n.baseId == '2481:11729') {
                  patch.addAll({
                    'x': tags.locationWidth + 8,
                    'w': tags.typeWidth,
                  });
                }
                if (n.baseId == '2481:11730') patch['w'] = tags.typeWidth - 16;
              }
              if (b.source == 'JOB-05' &&
                  ['2481:12216', '2481:12217'].contains(n.baseId)) {
                patch['w'] = 216.0;
              }
              if (n.baseId == '2481:12688') patch['w'] = 90.0;
              if (n.baseId == '2481:12689') {
                patch.addAll({'x': 8.0, 'w': 74.0, 'align': 'center'});
              }
              if (n.baseId == '2481:12690') {
                patch.addAll({'w': 69.0, 'x': 275.0});
              }
              if (n.baseId == '2481:12691') {
                patch.addAll({'w': 49.0, 'align': 'center'});
              }
              if (['2481:9006', '2481:9008', '2481:9010'].contains(n.baseId)) {
                patch['w'] = 276.0;
              }
              if (n.values['asset'] != null &&
                  !n.values['asset'].toString().endsWith('.svg')) {
                patch['asset'] = null;
                patch['remoteImage'] = r['_image'];
                patch['initials'] = initials(r['full_name'] ?? r['title']);
              }
              // Cover card portofolio: placeholder bawaan Figma berupa SVG,
              // jadi diganti gambar pertama jika ada. Tanpa gambar, placeholder
              // tetap tampil.
              final cover =
                  b.key == 'portfolios' &&
                  n.baseId == '2481:10226' &&
                  r['_image'] != null;
              if (cover) patch['remoteImage'] = r['_image'];
              if (b.key == 'portfolios') {
                patch.addAll(
                  categoryChipPatch(
                    n.baseId,
                    str(r['category'], 'Lainnya'),
                    n,
                    chipId: '2481:10237',
                    textId: '2481:10238',
                    capId: '2481:10239',
                    maxChip: 295,
                  ),
                );
                if (n.baseId == '2481:10238') {
                  patch['text'] = clipCategory(
                    str(r['category'], 'Lainnya'),
                    295,
                    16,
                  );
                }
              }
              return n.copy(values: patch, children: cover ? [] : null);
            })
            .copy(values: {'y': y, 'x': old.first.x});
        if (b.key == 'notifications') card = notificationCard(card, r);
        replacements.add(card);
        y += card.height + 16;
      }
      if (rows.isEmpty) {
        replacements.add(
          DesignNode({
            'id': 'empty',
            'name': 'empty',
            'x': 16.0,
            'y': start,
            'w': 358.0,
            'h': 180.0,
            'text': b.key == 'directory'
                ? 'Belum ada anggota yang sesuai. Coba kata kunci atau filter lain.'
                : 'Belum ada data untuk ditampilkan.',
          }),
        );
        y += 196;
      }
      final delta = y - 16 - end;
      final children = <DesignNode>[];
      bool inserted = false;
      for (final c in parent.children) {
        if (b.cards.contains(c.baseId)) {
          if (!inserted) {
            children.addAll(replacements);
            inserted = true;
          }
          continue;
        }
        children.add(c.y >= end ? c.copy(values: {'y': c.y + delta}) : c);
      }
      return parent.copy(
        values: {'h': parent.height + delta},
        children: children,
      );
    });
    root = root.map((n) {
      if (n.text != null &&
          RegExp(r'^\d+ (alumni|anggota)$').hasMatch(n.text!)) {
        return n.copy(
          values: {
            'text': '$count ${s.screen == 'DIR-01' ? 'anggota' : 'alumni'}',
          },
        );
      }
      return n;
    });
  }
  final overrides = <String, String>{};
  if (s.screen == 'DIR-12') {
    overrides.addAll({
      '2481:10125': s.directoryFailureMessage.title,
      '2481:10127': s.directoryFailureMessage.body,
    });
    root = root.map((n) {
      if (n.values['asset'] != null &&
          n.width >= 40 &&
          n.height >= 40 &&
          n.y < 400) {
        return n.copy(
          values: {
            'asset': null,
            'text': '!',
            'fontSize': 40.0,
            'weight': 700,
            'align': 'center',
            'color': 0xffba1a1a,
          },
        );
      }
      return n;
    });
  }
  if (s.screen == 'DIR-04') {
    final recent = [...s.data['search_history'] ?? <JsonRow>[]]
      ..sort(
        (a, b) =>
            str(b['last_used_at'], '').compareTo(str(a['last_used_at'], '')),
      );
    final template = s.catalog['DIR-04'].find('2481:9135')!;
    root = root.map((n) {
      if (n.baseId != '2481:9132') return n;
      return n.copy(
        children: [
          n.children.first,
          for (var i = 0; i < recent.take(4).length; i++)
            template
                .map(
                  (child) => child.copy(
                    values: {
                      'id': '${child.baseId}@history$i',
                      'historyKeyword': recent[i]['keyword'],
                      if (child.baseId == '2481:9140')
                        'text': recent[i]['keyword'],
                    },
                  ),
                )
                .copy(values: {'y': template.y + i * template.height}),
        ],
      );
    });
    if (recent.isEmpty) overrides['2481:9134'] = 'Belum ada pencarian terakhir';
  }
  final owner = s.selected['portfolio_owner'];
  if (s.screen.startsWith('PRT-') &&
      owner != null &&
      owner['id'] != s.repo.uid) {
    overrides['2481:10206'] = 'Portofolio';
    overrides['2481:10214'] = str(owner['full_name'], 'Portofolio anggota');
    overrides['2481:10216'] = owner['_sample'] != null
        ? 'Profil contoh · Buka proyek untuk melihat dan mengunduh gambarnya.'
        : 'Proyek yang dipublikasikan oleh pemilik profil.';
    root = root.map(
      (n) => (n.baseId == '2481:10283' || n.name == 'div.acts')
          ? n.copy(children: [])
          : n,
    );
  }

  if (s.screen == 'HOME-01') {
    final percentage = s.profileCompletion;
    overrides.addAll({
      '2481:6589': 'Halo, ${s.displayName} 👋\nSelamat datang di KonekSI',
      '2481:6611': '$percentage%',
    });
  }
  if (s.screen == 'ACC-07') {
    final cv = (s.data['cv_documents'] ?? []).firstOrNull;
    overrides.addAll({
      '2481:7787': str(cv?['file_name'], 'Belum ada CV'),
      '2481:7789': cv == null ? '' : fileDetails(cv),
    });
  }
  if (s.screen == 'AUTH-07') {
    root = root.map(
      (n) => ['2481:6140', '2481:6153'].contains(n.baseId)
          ? n.copy(
              values: {
                'border': (n.baseId == '2481:6140') == (s.role == 'mahasiswa')
                    ? 0xff006481
                    : 0xffe1e3e4,
                'bg': (n.baseId == '2481:6140') == (s.role == 'mahasiswa')
                    ? 0xffe7f6fd
                    : 0xffffffff,
              },
            )
          : n,
    );
  }
  if (['DIR-07', 'DIR-08'].contains(s.screen)) {
    root = root.map(
      (n) =>
          n.name == 'span.chip' && s.chosenSkills.contains(n.plainText.trim())
          ? n.copy(values: {'bg': 0xffbee9ff, 'border': 0xff006481})
          : n,
    );
  }

  final me = s.me;
  if (s.screen == 'MEN-02' && s.selected['mentor'] != null) {
    final m = s.selected['mentor']!;
    final topics = strings(m['topics']);
    overrides.addAll({
      '2481:11107': str(m['full_name']),
      '2481:11109': str(m['headline']),
      '2481:11112': at(topics, 0),
      '2481:11114': at(topics, 1),
      '2481:11116': 'Alumni SI · Angkatan ${str(m['entry_year'])}',
      '2481:11176': '',
      '2481:11178': '',
    });
  }
  if (s.screen == 'JOB-03' && s.selected['job'] != null) {
    final job = s.selected['job']!;
    final cv = (s.data['cv_documents'] ?? []).firstOrNull;
    overrides.addAll({
      '2481:12059': str(job['title']),
      '2481:12061': str(job['company']),
      '2481:12076': str(cv?['file_name'], 'Unggah CV terlebih dahulu'),
      '2481:12078': cv == null
          ? 'Pilih Ganti untuk mengunggah CV'
          : 'Dari CV & Dokumen',
    });
  }
  if (s.screen == 'HOME-03') {
    final notice = s.selected['notification'] ?? {};
    final request = s.selected['mentoring'] ?? {};
    overrides.addAll({
      '2481:6967': 'Anggota KonekSI',
      '2481:6969': 'Permintaan dari komunitas SI ITS',
      '2481:6972': str(notice['title'], 'Detail notifikasi'),
      '2481:6974': date(notice['created_at']),
      '2481:6977': '',
      '2481:6978': str(notice['body'], ''),
      '2481:6979': '',
      '2481:6980': '',
      '2481:6987': str(request['goals'], ''),
      '2481:6992': date(request['proposed_start'], time: true),
      '2481:6997': '',
    });
  }

  if (s.screen.startsWith('ACC-')) {
    overrides.addAll({
      '2481:7260': s.displayName,
      '2481:7257': initials(me['full_name']),
      '2481:7262': str(me['job_title']),
      '2481:7264': s.academicDescription,
      '2481:7276': str(s.repo.client?.auth.currentUser?.email ?? me['email']),
      '2481:7285': str(me['phone']),
      '2481:7295': str(me['city']),
      '2481:7300': str(me['bio']),
      '2481:7081': s.displayName,
      '2481:7083': s.academicDescription,
      '2481:7089': s.emailVerified ? 'Email terverifikasi' : 'Belum verifikasi',
      '2481:7092': 'Profil ${s.profileCompletion}% lengkap',
    });
  }
  final p = s.selected['person'];
  if (p != null && ['DIR-02', 'DIR-10'].contains(s.screen)) {
    final skills = strings(p['skills']);
    overrides.addAll({
      '2481:9821': initials(p['full_name']),
      '2481:9824': str(p['full_name']),
      '2481:9826': roleCompany(p),
      '2481:9828': directoryYearLabel(p),
      '2481:9833': str(p['city']),
      '2481:9857': str(p['bio'], 'Belum ada ringkasan.'),
      '2481:9870': at(skills, 0),
      '2481:9872': at(skills, 1),
      '2481:9874': skills.skip(2).join(' · '),
      '2481:8716': str(p['full_name']),
      '2481:8718': '${str(p['job_title'])} · Angkatan ${str(p['entry_year'])}',
      '2481:8735': str(p['linkedin_url'], 'Tautan belum ditambahkan'),
      '2481:8750': str(p['bio'], 'Belum ada ringkasan.'),
      '2481:8763': at(skills, 0),
      '2481:8765': at(skills, 1),
      '2481:8767': at(skills, 2),
      '2481:8769': at(skills, 3),
      '2481:8771': at(skills, 4),
      '2481:8773': at(skills, 5),
    });
    {
      final ex = (p['experiences'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final ed = (p['education'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      overrides.addAll({
        '2481:9892': ex.isEmpty ? '' : date(ex.first['start_date']),
        '2481:9894': ex.isEmpty
            ? 'Belum ada pengalaman.'
            : '${ex.first['position']} · ${ex.first['organization']}',
        '2481:9896': ex.isEmpty ? '' : str(ex.first['description'], ''),
        '2481:9902': ex.length < 2 ? '' : date(ex[1]['start_date']),
        '2481:9904': ex.length < 2
            ? ''
            : roleCompany({
                'job_title': ex[1]['position'],
                'company': ex[1]['organization'],
              }),
        '2481:9906': ex.length < 2 ? '' : str(ex[1]['description'], ''),
        '2481:9919': ed.isEmpty
            ? 'Belum ada pendidikan.'
            : str(ed.first['institution']),
        '2481:9921': ed.isEmpty
            ? ''
            : '${str(ed.first['start_year'])} — ${str(ed.first['end_year'])}',
        '2481:9940': str(p['_project']?['title'], 'Lihat portofolio'),
        '2481:9942': p['_project'] != null
            ? 'Pratinjau dan unduh gambar'
            : 'Lihat proyek yang dipublikasikan',
        '2481:8792': ex.isEmpty
            ? 'Belum ada pengalaman.'
            : str(ex.first['position']),
        '2481:8794': ex.isEmpty ? '' : date(ex.first['start_date']),
        '2481:8796': ex.isEmpty ? '' : str(ex.first['organization']),
        '2481:8798': ex.isEmpty ? '' : str(ex.first['description'], ''),
        '2481:8806': '',
        '2481:8808': '',
        '2481:8810': '',
        '2481:8812': '',
        '2481:8819': '',
        '2481:8821': '',
        '2481:8823': '',
        '2481:8825': '',
        '2481:8845': ed.isEmpty
            ? 'Belum ada pendidikan.'
            : str(ed.first['institution']),
        '2481:8847': ed.isEmpty ? '' : str(ed.first['degree']),
        '2481:8869': 'Hanya jika pemilik mengizinkan',
        '2481:8884': '',
      });
    }
  }
  final j = s.selected['job'];
  if (j != null && s.screen == 'JOB-02') {
    overrides.addAll({
      '2481:11862': str(j['workplace']),
      '2481:11864': str(j['employment_type']).replaceAll('_', ' '),
      '2481:11867': fitText(str(j['title']), 250, 11.8),
      '2481:11869': fitText(str(j['company']), 250, 7.4),
      '2481:11875': str(j['location']),
      '2481:11880': str(j['employment_type']).replaceAll('_', ' '),
      '2481:11885': j['closes_at'] == null
          ? 'Tidak ditentukan'
          : date(j['closes_at']),
      '2481:11890': date(j['created_at']),
      '2481:11899': str(j['referrer_name'], 'Jaringan Alumni SI ITS'),
      '2481:11901': '',
      '2481:11916': str(j['description']),
    });
  }
  final pr = s.selected['portfolio'];
  if (pr != null && ['PRT-02', 'PRT-05'].contains(s.screen)) {
    overrides.addAll({
      '2481:10382': str(pr['title']),
      '2481:10384': str(pr['description']),
      '2481:10378': str(pr['category'], 'Lainnya'),
      '2481:10380': '${date(pr['started_on'])} — ${date(pr['finished_on'])}',
      '2481:10391': str(pr['project_role']),
      '2481:10396': str(pr['team']),
      '2481:10401': joined(pr['tools']),
      '2481:10406': pr['is_published'] == true ? 'Dipublikasikan' : 'Draf',
      '2481:10419': at(strings(pr['technologies']), 0),
      '2481:10421': at(strings(pr['technologies']), 1),
      '2481:10423': at(strings(pr['technologies']), 2),
      if (pr['_brief'] != null) '2481:10433': 'Dokumen proyek',
      '2481:10439': pr['_brief'] == null
          ? str(pr['project_url'], 'Belum ada tautan')
          : 'Lihat ringkasan proyek (PDF)',
    });
  }
  final act = s.selected['activity'];
  if (act != null && s.screen == 'IKS-02') {
    overrides.addAll({
      '2481:12853': str(act['title']),
      '2481:12851':
          const {
            'seminar': 'Seminar',
            'workshop': 'Workshop',
            'career': 'Career',
          }[act['category']] ??
          str(act['category']),
      '2481:12868': date(act['starts_at']),
      '2481:12873': DateTime.tryParse(str(act['starts_at'])) == null
          ? '—'
          : DateFormat('HH:mm')
                .format(DateTime.parse(act['starts_at']).toLocal()),
      '2481:12878': str(act['location']),
      '2481:12884': str(act['description']),
      '2481:12890':
          '${math.max((act['activity_photos'] as List? ?? []).length, (act['_images'] as List? ?? []).length)} foto',
    });
  }
  final req = s.selected['mentoring'];
  if (req != null && s.screen == 'MEN-05') {
    final mentor = s.record('mentor', req['mentor_id']) ?? {};
    // Perubahan 15 Des: tampilan dari sisi alumni menampilkan data mahasiswa,
    // durasi dihitung dari jadwal, dan "Media" menunjukkan tautan pertemuan.
    final asMentor = req['mentor_id'] == s.repo.uid;
    final start = DateTime.tryParse(
      '${req['confirmed_start'] ?? req['proposed_start'] ?? ''}',
    );
    final end = DateTime.tryParse(
      '${req['confirmed_end'] ?? req['proposed_end'] ?? ''}',
    );
    final minutes = start != null && end != null
        ? end.difference(start).inMinutes
        : null;
    overrides.addAll({
      '2481:11488': asMentor
          ? str(req['student_name'], 'Mahasiswa')
          : str(req['mentor_name'], str(mentor['full_name'], 'Mentor alumni')),
      '2481:11490': asMentor
          ? 'Mahasiswa pengaju sesi'
          : str(mentor['headline']),
      '2481:11495': status(req['status']),
      '2481:11501': str(req['goals']),
      '2481:11506': date(
        req['confirmed_start'] ?? req['proposed_start'],
        time: true,
      ),
      '2481:11511': minutes == null || minutes <= 0
          ? 'Menunggu jadwal'
          : minutes % 60 == 0
          ? '${minutes ~/ 60} jam'
          : '$minutes menit',
      '2481:11516': str(req['meeting_url'], '').isEmpty
          ? (req['status'] == 'accepted'
                ? 'Tautan belum diisi mentor'
                : 'Menunggu persetujuan mentor')
          : str(req['meeting_url']),
      '2481:11538': date(req['created_at'], time: true),
      '2481:11549': date(req['responded_at'], time: true),
      '2481:11560': req['status'] == 'accepted'
          ? date(req['responded_at'], time: true)
          : '—',
      '2481:11570': req['status'] == 'accepted'
          ? date(req['confirmed_start'], time: true)
          : '—',
      '2481:11587': str(req['response_note'], 'Belum ada catatan dari mentor.'),
    });
  }
  final ref = s.selected['referral'];
  if (ref != null && s.screen == 'JOB-06') {
    final job =
        s.record('job', ref['job_id']) ??
        Map<String, dynamic>.from(ref['jobs'] ?? {});
    overrides.addAll({
      '2481:12353': fitText(str(job['title']), 172, 8.1),
      '2481:12355': fitText(str(job['company']), 172, 7.3),
      '2481:12360': status(ref['status']),
      '2481:12366': fitText(
        str(job['referrer_name'], 'Alumni pemberi referral'),
        244,
        7.8,
      ),
      '2481:12371': fitText(
        str(ref['cv_file_name'], 'Tidak dilampirkan'),
        244,
        7.8,
      ),
      '2481:12376': date(ref['created_at']),
      '2481:12398': date(ref['created_at'], time: true),
      '2481:12409': date(ref['responded_at'], time: true),
      '2481:12420': ref['status'] == 'approved'
          ? date(ref['responded_at'], time: true)
          : '—',
      '2481:12429': status(ref['status']),
      '2481:12438': str(ref['response_note'], 'Belum ada tanggapan.'),
    });
  }
  if (j != null && s.screen == 'JOB-02') {
    // Kotak teks pada desain berlebar tetap (dari contoh Figma); lebarkan agar
    // data asli (lokasi, tipe, nama referrer) tidak terpotong.
    double chipWidth(String text) => (text.length * 7.7 + 24).ceilToDouble();
    final firstChip = chipWidth(str(j['workplace']));
    final secondChip = chipWidth(
      str(j['employment_type']).replaceAll('_', ' '),
    );
    root = root.map((n) {
      switch (n.baseId) {
        case '2481:11861':
          return n.copy(values: {'w': firstChip});
        case '2481:11862':
          return n.copy(values: {'w': firstChip - 24});
        case '2481:11863':
          return n.copy(values: {'x': firstChip + 8, 'w': secondChip});
        case '2481:11864':
          return n.copy(values: {'w': secondChip - 24});
        case '2481:11868':
        case '2481:11869':
          return n.copy(values: {'w': 250.0});
        case '2481:11874':
          return n.copy(values: {'x': 64.0, 'w': 260.0});
        case '2481:11875':
          return n.copy(values: {'w': 260.0, 'align': 'right'});
        case '2481:11879':
          return n.copy(values: {'x': 164.0, 'w': 160.0});
        case '2481:11880':
          return n.copy(values: {'w': 160.0, 'align': 'right'});
        case '2481:11897':
        case '2481:11898':
        case '2481:11899':
        case '2481:11900':
        case '2481:11901':
          return n.copy(values: {'w': 268.0});
        default:
          return n;
      }
    });
    root = reflowJobDetail(root, j);
  }
  if (s.screen == 'JOB-06') {
    // Lebar kotak desain berasal dari contoh Figma; lebarkan agar data asli muat.
    // Langkah progres hanya bercentang jika status referral memang sudah sampai
    // di langkah itu (desain Figma menampilkan semua langkah selesai).
    final refStatus = s.selected['referral']?['status'];
    final reviewed = ['in_review', 'approved', 'rejected'].contains(refStatus);
    final referred = refStatus == 'approved';
    const doneGrey = 4292994020;
    DesignNode pending(DesignNode n) =>
        n.copy(values: {'bg': 4294967295, 'border': doneGrey});
    DesignNode greyLine(DesignNode n) => n.copy(values: {'bg': doneGrey});
    root = root.map((n) {
      switch (n.baseId) {
        case '2481:12370':
          return n.copy(values: {'x': 80.0, 'w': 244.0});
        case '2481:12371':
          return n.copy(values: {'w': 244.0});
        case '2481:12401':
          return reviewed ? n : pending(n);
        case '2481:12402':
          return reviewed ? n : n.copy(values: {'opacity': 0.0});
        case '2481:12404':
          return referred ? n : greyLine(n);
        case '2481:12393':
          return reviewed ? n : greyLine(n);
        case '2481:12412':
          return referred ? n : pending(n);
        case '2481:12413':
          return referred ? n : n.copy(values: {'opacity': 0.0});
        case '2481:12415':
          return referred ? n : greyLine(n);
        case '2481:12355':
          return n.copy(values: {'w': 172.0});
        case '2481:12365':
          return n.copy(values: {'x': 80.0, 'w': 244.0});
        case '2481:12366':
          return n.copy(values: {'w': 244.0});
        default:
          return n;
      }
    });
  }
  root = root.map((n) {
    if (overrides.containsKey(n.baseId)) {
      return n.copy(values: {'text': overrides[n.baseId]});
    }
    if (n.values['asset'] != null &&
        !n.values['asset'].toString().endsWith('.svg')) {
      final self = n.name == 'budi_santoso.jpg' || n.name == 'nadia_putri.jpg';
      final detailPerson =
          ['DIR-02', 'DIR-10'].contains(s.screen) &&
          s.selected['person'] != null;
      final detailPortfolio =
          s.screen.startsWith('PRT-') && s.selected['portfolio'] != null;
      final detailActivity =
          s.screen == 'IKS-02' && s.selected['activity'] != null;
      final record = self
          ? me
          : detailPerson
          ? s.selected['person']
          : detailPortfolio
          ? s.selected['portfolio']
          : detailActivity
          ? s.selected['activity']
          : null;
      if (record != null) {
        return n.copy(
          values: {
            'asset': null,
            'remoteImage': record['_image'],
            'initials': initials(record['full_name'] ?? record['title']),
          },
        );
      }
    }

    return n;
  });
  return bindDocumentsAndDirectory(s, bindFunctionality(s, root));
}

double categoryTextWidth(String text) => text.length * 6.8;

String clipCategory(String text, double maxChip, double extra) {
  final maxChars = ((maxChip - extra) / 6.8).floor();
  return text.length <= maxChars
      ? text
      : '${text.substring(0, math.max(1, maxChars - 1))}…';
}

Map<String, dynamic> categoryChipPatch(
  String baseId,
  String category,
  DesignNode node, {
  required String chipId,
  required String textId,
  required String capId,
  required double maxChip,
}) {
  if (![chipId, textId, capId].contains(baseId)) return const {};
  final text = clipCategory(category, maxChip, 16);
  final textWidth = math.max(34.0, categoryTextWidth(text));
  final chipWidth = textWidth + 16;
  if (baseId == chipId) return {'w': math.max(node.width, chipWidth)};
  if (baseId == textId) return {'w': math.max(node.width, textWidth)};
  return {'x': math.max(node.x, chipWidth + 8)};
}

DesignNode fitCategoryChip(
  DesignNode root,
  String category, {
  required String chipId,
  required String textId,
  required String capId,
  required double maxChip,
}) {
  final chip = root.find(chipId);
  final text = root.find(textId);
  final cap = root.find(capId);
  if (chip == null || text == null || cap == null) return root;
  final extra = chip.width - text.width;
  final shown = clipCategory(category, maxChip, extra);
  final textWidth = math.max(text.width, categoryTextWidth(shown));
  final chipWidth = textWidth + extra;
  return root.map((n) {
    if (n.baseId == chipId) return n.copy(values: {'w': chipWidth});
    if (n.baseId == textId) {
      return n.copy(values: {'w': textWidth, 'text': shown});
    }
    if (n.baseId == capId) return n.copy(values: {'x': chipWidth + 8});
    return n;
  });
}
