// ignore_for_file: deprecated_member_use
// Material remains compatible with the Flutter version used by the project.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/progress/app_state.dart';
import '../../app/progress/form_bindings.dart';
import '../config/academic_options.dart';
import 'design_node.dart';
import 'media_gallery.dart';
import 'request_timeline.dart';

typedef NodeAction = Future<void> Function(DesignNode node);

class DesignCanvas extends StatelessWidget {
  final AppState state;
  final NodeAction onAction;
  final Future<void> Function(String key, DesignNode node) onPick;
  const DesignCanvas({
    super.key,
    required this.state,
    required this.onAction,
    required this.onPick,
  });
  @override
  Widget build(BuildContext context) {
    final root = state.view;
    final fieldNodes = root.walk
        .where((n) => ['div.input', 'div.textarea'].contains(n.name))
        .toList();
    final fields = <String, String>{};
    final keys = formFields[state.screen] ?? <String>[];
    for (var i = 0; i < math.min(fieldNodes.length, keys.length); i++) {
      fields[fieldNodes[i].baseId] =
          fieldNodes[i].values['field'] as String? ?? keys[i];
    }
    for (final node in fieldNodes) {
      if (node.values['field'] is String) {
        fields[node.baseId] = node.values['field'];
      }
    }
    final toggleNodes = root.walk.where((n) => n.name == 'div.toggle').toList();
    final toggles = <String, String>{};
    final tk = settingFields[state.screen] ?? <String>[];
    for (var i = 0; i < math.min(toggleNodes.length, tk.length); i++) {
      toggles[toggleNodes[i].baseId] = tk[i];
    }
    Widget render(DesignNode n) => NodeWidget(
      key: ValueKey(n.id),
      node: n,
      state: state,
      onAction: onAction,
      onPick: onPick,
      fields: fields,
      toggles: toggles,
    );
    final overlays = root.children
        .where((n) => n.name.startsWith('div.sheet'))
        .toList();
    final header = root.children
        .where(
          (n) =>
              n.name == 'div.status' ||
              n.name == 'div.appbar' ||
              n.name == 'div.between',
        )
        .toList();
    final footer = root.children
        .where((n) => n.name == 'div.bnav' || n.name == 'div.actionbar')
        .toList();
    final content = root.children
        .where(
          (n) =>
              !header.contains(n) &&
              !footer.contains(n) &&
              !overlays.contains(n),
        )
        .toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(430.0, constraints.maxWidth);
        final scale = width / 390;
        final logicalHeight = constraints.maxHeight / scale;
        Widget fixed(DesignNode n) =>
            SizedBox(width: 390, height: n.height, child: render(n));
        final top = header.where((n) => n.name != 'div.status').toList();
        return Center(
          child: SizedBox(
            width: width,
            height: constraints.maxHeight,
            child: OverflowBox(
              alignment: Alignment.topLeft,
              maxWidth: 390,
              minWidth: 390,
              maxHeight: logicalHeight,
              minHeight: logicalHeight,
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 390,
                  height: logicalHeight,
                  child: ColoredBox(
                    color: Color(root.values['bg'] ?? 0xfff8f9fa),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Column(
                            children: [
                              ...top.map(fixed),
                              Expanded(
                                child: SingleChildScrollView(
                                  key: PageStorageKey(state.screen),
                                  keyboardDismissBehavior:
                                      ScrollViewKeyboardDismissBehavior.onDrag,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: content.map(fixed).toList(),
                                  ),
                                ),
                              ),
                              ...footer.map(fixed),
                            ],
                          ),
                        ),
                        for (final n in overlays)
                          if (n.name == 'div.sheet-bg')
                            Positioned.fill(
                              child: render(
                                n.copy(
                                  values: {'w': 390.0, 'h': logicalHeight},
                                ),
                              ),
                            )
                          else
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              height: n.height,
                              child: render(n),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class NodeWidget extends StatelessWidget {
  final DesignNode node;
  final AppState state;
  final NodeAction onAction;
  final Future<void> Function(String key, DesignNode node) onPick;
  final Map<String, String> fields, toggles;
  const NodeWidget({
    super.key,
    required this.node,
    required this.state,
    required this.onAction,
    required this.onPick,
    required this.fields,
    required this.toggles,
  });
  Color? color(String key) =>
      node.values[key] is int ? Color(node.values[key]) : null;
  @override
  Widget build(BuildContext context) {
    final n = node;
    if (n.name == 'profile-files') {
      final example = n.values['example'] == true;
      Widget button(String action, String label, IconData icon) => Expanded(
        child: OutlinedButton.icon(
          onPressed: () => onAction(n.copy(values: {'action': action})),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xffbed3db)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: Icon(icon, size: 18),
          label: Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      );
      return Column(
        children: [
          if (example)
            const SizedBox(
              height: 28,
              child: Center(
                child: Text(
                  'Profil contoh · Data fiktif',
                  style: TextStyle(
                    color: Color(0xff006481),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          Expanded(
            child: Row(
              children: [
                if (n.values['bio'] == true)
                  button('preview-bio', 'Lihat biografi', Icons.badge_outlined),
                if (n.values['bio'] == true && n.values['cv'] == true)
                  const SizedBox(width: 10),
                if (n.values['cv'] == true)
                  button('view-cv', 'Lihat CV', Icons.description_outlined),
              ],
            ),
          ),
        ],
      );
    }
    if (n.name == 'attachment') {
      return OutlinedButton.icon(
        onPressed: n.values['disabled'] == true ? null : () => onAction(n),
        icon: const Icon(Icons.description_outlined, size: 18),
        label: Text(
          n.text ?? 'Lihat dokumen',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }
    if (n.name == 'auth-role-radio') {
      final selected = n.values['selected'] == true;
      return Semantics(
        selected: selected,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? const Color(0xff006481)
                  : const Color(0xffbec8cf),
              width: 2,
            ),
          ),
          child: selected
              ? const SizedBox(
                  width: 12,
                  height: 12,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xff006481),
                      shape: BoxShape.circle,
                    ),
                  ),
                )
              : null,
        ),
      );
    }
    if (n.name == 'auth-password-rule') {
      final passed = n.values['passed'] == true;
      return Semantics(
        label: passed ? 'Memenuhi syarat' : 'Belum memenuhi syarat',
        child: Icon(
          passed ? Icons.check : Icons.close,
          size: 14,
          color: passed ? const Color(0xff167c43) : const Color(0xffba1a1a),
        ),
      );
    }
    if (n.name == 'auth-consent-box') {
      return Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: state.terms ? const Color(0xff006481) : Colors.white,
          border: Border.all(color: const Color(0xff006481), width: 2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: state.terms
            ? const Icon(Icons.check, size: 14, color: Colors.white)
            : null,
      );
    }
    if (n.name == 'request-timeline') {
      return RequestTimeline(
        request: Map<String, dynamic>.from(n.values['request']),
      );
    }
    if (n.name == 'gallery') {
      final gallery = DesignGallery(
        images: (n.values['images'] as List? ?? []).cast<String>(),
        onOpen: (index) => onAction(n.copy(values: {'imageIndex': index})),
      );
      final galleryRadius = (n.values['radius'] as num? ?? 0).toDouble();
      return galleryRadius > 0
          ? ClipRRect(
              borderRadius: BorderRadius.circular(galleryRadius),
              child: gallery,
            )
          : gallery;
    }
    if (n.name == 'thumbnails') {
      final images = (n.values['images'] as List? ?? []).cast<String>();
      if (images.isEmpty) {
        return const Center(child: Text('Belum ada dokumentasi.'));
      }
      return ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (_, i) => const SizedBox(width: 8),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => onAction(n.copy(values: {'imageIndex': i})),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(width: 104, child: designImage(images[i])),
          ),
        ),
      );
    }
    if (n.name == 'upload-preview') {
      final files = (n.values['files'] as List).cast<Map<String, dynamic>>();
      return Column(
        children: [
          Expanded(
            child: Row(
              children: [
                for (final file in files)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: file['extension'] == 'pdf'
                          ? const Icon(Icons.picture_as_pdf_outlined)
                          : Image.memory(
                              file['bytes'],
                              fit: BoxFit.cover,
                              errorBuilder: (_, e, st) => const Icon(
                                Icons.image_not_supported_outlined,
                              ),
                            ),
                    ),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => onAction(n.copy(values: {'name': 'div.upload'})),
            child: Text('${files.length} file dipilih · Ganti'),
          ),
        ],
      );
    }
    if (state.screen == 'AUTH-01' && n.name == 'div.progress') {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(seconds: 6),
        builder: (_, value, child) => LinearProgressIndicator(
          value: value,
          color: const Color(0xff006481),
          backgroundColor: const Color(0xffedeeef),
          borderRadius: BorderRadius.circular(3),
        ),
      );
    }
    if (n.name == 'empty') {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            n.text ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Color(0xff6e797f)),
          ),
        ),
      );
    }
    if (fields.containsKey(n.baseId)) return _input(context, fields[n.baseId]!);
    if (toggles.containsKey(n.baseId)) {
      final settingKey = toggles[n.baseId]!;
      return Semantics(
        label: settingKey,
        toggled: state.setting(settingKey),
        child: GestureDetector(
          onTap: () => _toggleSetting(settingKey),
          child: Container(
            decoration: BoxDecoration(
              color: state.setting(settingKey)
                  ? const Color(0xff006481)
                  : const Color(0xffbec8cf),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: state.setting(settingKey)
                ? Alignment.centerRight
                : Alignment.centerLeft,
            padding: const EdgeInsets.all(3),
            child: SizedBox(
              width: n.height - 6,
              height: n.height - 6,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (n.name == 'div.checkrow') {
      // JOB-07: tiap keuntungan punya status centang sendiri (disimpan di
      // form 'benefits', satu per baris). Layar lain tetap memakai state.terms.
      final benefitScreen = state.screen == 'JOB-07';
      final benefitLabel = n.plainText.trim();
      final checked = benefitScreen
          ? state.value('benefits').split('\n').contains(benefitLabel)
          : state.terms;
      final children = [
        for (var i = 0; i < n.children.length; i++)
          i == 0
              ? state.screen == 'AUTH-10'
                    ? n.children[i].copy(
                        values: {'name': 'auth-consent-box'},
                        children: [],
                      )
                    : n.children[i].copy(
                        values: {'bg': checked ? 0xff006481 : 0xffffffff},
                        children: checked ? n.children[i].children : [],
                      )
              : n.children[i],
      ];
      return Semantics(
        checked: checked,
        label: n.plainText,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (benefitScreen) {
              final chosen = state
                  .value('benefits')
                  .split('\n')
                  .where((v) => v.isNotEmpty)
                  .toList();
              if (chosen.contains(benefitLabel)) {
                chosen.remove(benefitLabel);
              } else {
                chosen.add(benefitLabel);
              }
              state.field('benefits', chosen.join('\n'));
            } else {
              state.terms = !state.terms;
            }
            state.update();
          },
          child: NodeWidget(
            node: n.copy(values: {'name': 'consent'}, children: children),
            state: state,
            onAction: onAction,
            onPick: onPick,
            fields: fields,
            toggles: toggles,
          ),
        ),
      );
    }
    final check = n.name.contains('check') && n.width <= 24 && n.height <= 24;
    if (check) {
      return GestureDetector(
        onTap: () {
          state.terms = !state.terms;
          state.update();
        },
        child: Container(
          decoration: BoxDecoration(
            color: state.terms ? const Color(0xff006481) : Colors.white,
            border: Border.all(color: const Color(0xffbec8cf)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: state.terms
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : null,
        ),
      );
    }
    Widget? body;
    if (n.text != null) {
      final font = (n.values['fontSize'] as num? ?? 14).toDouble();
      final leading = (n.values['lineHeight'] as num? ?? font * 1.2).toDouble();
      body = Align(
        alignment: n.values['align'] == 'center'
            ? Alignment.center
            : n.values['align'] == 'right'
            ? Alignment.centerRight
            : Alignment.centerLeft,
        child: Text.rich(
          TextSpan(
            children:
                (n.values['runs'] is List &&
                    (n.values['runs'] as List).map((r) => r['text']).join() ==
                        n.text)
                ? (n.values['runs'] as List)
                      .map(
                        (r) => TextSpan(
                          text: r['text'],
                          style: TextStyle(
                            color: r['color'] is int ? Color(r['color']) : null,
                            fontWeight: r['weight'] is num
                                ? FontWeight.values[((r['weight'] as num)
                                                  .toInt() ~/
                                              100 -
                                          1)
                                      .clamp(0, 8)]
                                : null,
                          ),
                        ),
                      )
                      .toList()
                : [TextSpan(text: n.text!)],
          ),
          maxLines: math.max(1, (n.height / math.max(leading, 1)).round()),
          overflow: TextOverflow.clip,
          textAlign: n.values['align'] == 'center'
              ? TextAlign.center
              : n.values['align'] == 'right'
              ? TextAlign.right
              : TextAlign.left,
          style: TextStyle(
            fontFamily: 'WorkSans',
            fontSize: font,
            height: leading / font,
            fontWeight:
                FontWeight.values[((n.values['weight'] as num? ?? 400)
                                .toInt() ~/
                            100 -
                        1)
                    .clamp(0, 8)],
            letterSpacing: (n.values['letterSpacing'] as num? ?? 0).toDouble(),
            color: color('color') ?? const Color(0xff191c1d),
          ),
          textHeightBehavior: const TextHeightBehavior(
            applyHeightToFirstAscent: false,
            applyHeightToLastDescent: false,
          ),
        ),
      );
    } else if (n.values['remoteImage'] != null) {
      body = designImage(n.values['remoteImage']);
    } else if (n.values['asset'] != null) {
      final asset = n.values['asset'] as String;
      body = asset.endsWith('.svg')
          ? SvgPicture.asset(asset, fit: BoxFit.contain)
          : Image.asset(asset, fit: BoxFit.cover);
    } else if (n.values['initials'] != null) {
      body = _initials(n);
    } else if (n.children.isNotEmpty) {
      body = Stack(
        clipBehavior: Clip.none,
        children: n.children
            .map(
              (c) => Positioned(
                left: c.x,
                top: c.y,
                width: math.max(0, c.width),
                height: math.max(0, c.height),
                child: NodeWidget(
                  key: ValueKey(c.id),
                  node: c,
                  state: state,
                  onAction: onAction,
                  onPick: onPick,
                  fields: fields,
                  toggles: toggles,
                ),
              ),
            )
            .toList(),
      );
    }
    if (n.name == 'div.scrollx') {
      final width = n.children.fold(
        n.width,
        (double w, DesignNode c) => math.max(w, c.x + c.width),
      );
      body = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: width, height: n.height, child: body),
      );
    }
    final radius = (n.values['radius'] as num? ?? 0).toDouble();
    Border? border;
    final bc = color('border');
    if (bc != null) {
      final side = BorderSide(
        color: bc,
        width: (n.values['borderWidth'] as num? ?? 1).toDouble(),
      );
      border = switch (n.values['borderEdge']) {
        'b' => Border(bottom: side),
        't' => Border(top: side),
        'l' => Border(left: side),
        'r' => Border(right: side),
        _ => Border.fromBorderSide(side),
      };
    }
    final gradient = n.values['gradient'] as List?;
    Widget result = Container(
      decoration: BoxDecoration(
        color: gradient == null ? color('bg') : null,
        gradient: gradient == null
            ? null
            : LinearGradient(
                begin: n.values['gradientHorizontal'] == true
                    ? Alignment.centerLeft
                    : Alignment.topCenter,
                end: n.values['gradientHorizontal'] == true
                    ? Alignment.centerRight
                    : Alignment.bottomCenter,
                colors: gradient.map((v) => Color(v as int)).toList(),
              ),
        border: border,
        borderRadius: radius > 0 && n.values['borderEdge'] == null
            ? BorderRadius.circular(radius)
            : null,
        boxShadow: n.values['shadow'] == true
            ? [
                const BoxShadow(
                  offset: Offset(0, 1),
                  blurRadius: 2,
                  color: Color(0x14000000),
                ),
              ]
            : null,
      ),
      child: body,
    );
    if (radius > 0) {
      result = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: result,
      );
    } else if (n.values['clip'] == true) {
      result = ClipRect(child: result);
    }
    if (n.values['opacity'] != null) {
      result = Opacity(
        opacity: (n.values['opacity'] as num).toDouble(),
        child: result,
      );
    }
    if (_interactive(n) && n.values['disabled'] != true) {
      result = Semantics(
        button: true,
        label: n.plainText.isEmpty ? n.name : n.plainText,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onAction(n),
            child: result,
          ),
        ),
      );
    }

    // Label dan area baris pengaturan juga bisa ditekan, bukan hanya switch.
    // Pengait dibatasi pada ACC-09/ACC-10 agar interaksi layar lain tetap sama.
    final settingsRowKey =
        ['ACC-09', 'ACC-10'].contains(state.screen) && n.name == 'div.between'
        ? n.children
              .map((child) => toggles[child.baseId])
              .whereType<String>()
              .firstOrNull
        : null;
    if (settingsRowKey != null) {
      result = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _toggleSetting(settingsRowKey),
          child: result,
        ),
      );
    }

    return result;
  }

  void _toggleSetting(String key) {
    state.settings[key] = !state.setting(key);
    state.update();
  }

  Widget _initials(DesignNode n) => ColoredBox(
    color: const Color(0xffbee9ff),
    child: Center(
      child: Text(
        n.values['initials'] ?? '',
        style: TextStyle(
          color: const Color(0xff006481),
          fontSize: math.min(18, n.height / 3),
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
  bool _interactive(DesignNode n) =>
      state.screen == 'DIR-04' && n.name == 'div.between' ||
      state.screen.startsWith('DIR-') &&
          [
            '2481:8477',
            '2481:8479',
            '2481:8970',
            '2481:8972',
            '2481:9695',
            '2481:9697',
          ].contains(n.baseId) ||
      n.values['clickable'] == true ||
      n.values['action'] != null ||
      n.values['recordId'] != null && n.name == 'div.card' ||
      [
        'div.btn',
        'div.iconbtn',
        'div.menu-item',
        'div.back',
        'div.upload',
        'span.link',
        'span.chip',
        'span.tab',
        'div.sheet-bg',
      ].contains(n.name) ||
      n.text != null &&
          [
            'Beranda',
            'Direktori',
            'Job Referral',
            'Mentoring',
            'IKASI',
            'Pengajuan Saya',
            'Cari Mentor',
            'Lowongan',
            'Lupa kata sandi?',
            'Daftar',
            'Masuk',
            'Lihat semua',
            'Lihat profil',
            'Detail',
            'Edit',
            'Hapus',
            'Ganti',
            'Pilih file',
            'Ubah foto',
            'Ganti CV',
            'Lihat dokumen',
            'Hapus CV',
            'Tandai dibaca',
            'Muat notifikasi lainnya',
          ].contains(n.text);
  Widget _input(BuildContext context, String key) {
    final manualAlumniYear =
        state.screen == 'AUTH-09' && key == 'graduation_year';
    if (!manualAlumniYear &&
        (AcademicOptions.isYear(key) || key == 'department_code')) {
      return AcademicDesignSelect(state: state, field: key, node: node);
    }
    final selectable =
        [
          'department_code',
          'employment_type',
          'category',
          'slot_id',
          'started_on',
          'finished_on',
          'starts_at',
          'closes_at',
          'time',
        ].contains(key) ||
        (['DIR-07', 'DIR-08'].contains(state.screen) &&
            ['year', 'company', 'job_title'].contains(key));
    if (selectable) {
      var decorated = node;
      final value = state.value(key);
      if (value.isNotEmpty) {
        var display = value;
        if (key == 'department_code') {
          display =
              (state.data['departments'] ?? [])
                  .where((r) => r['code'] == value)
                  .firstOrNull?['name'] ??
              value;
        }
        if (key == 'employment_type') {
          display =
              {
                'full_time': 'Full-time',
                'part_time': 'Part-time',
                'contract': 'Kontrak',
                'internship': 'Magang',
                'freelance': 'Freelance',
              }[value] ??
              value;
        }
        if (key == 'slot_id') {
          // Perubahan 15 Des: tampilkan jadwal dalam format yang mudah dibaca
          // (bukan teks ISO mentah) dan dukung waktu usulan mahasiswa.
          final slot = (state.data['mentor_slots'] ?? [])
              .where((r) => r['id'] == value)
              .firstOrNull;
          final usulan = value == 'usulan';
          final when = DateTime.tryParse(
            '${usulan ? state.value('proposed_start') : slot?['starts_at'] ?? ''}',
          );
          display = when == null
              ? 'Jadwal dipilih'
              : '${usulan ? 'Usulan: ' : ''}${mentoringSlotLabel(when)}';
        }
        bool replaced = false;
        decorated = node.map((n) {
          if (n.text != null && !replaced) {
            replaced = true;
            return n.copy(values: {'text': display, 'color': 0xff191c1d});
          }
          return n;
        });
      }
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onPick(key, node),
        child: IgnorePointer(
          child: NodeWidget(
            node: decorated,
            state: state,
            onAction: onAction,
            onPick: onPick,
            fields: const {},
            toggles: toggles,
          ),
        ),
      );
    }
    final isSearch = key == 'keyword';
    final isPassword = key.contains('password');
    return NativeDesignInput(
      key: ValueKey('${state.screen}:${node.id}'),
      node: node,
      state: state,
      field: key,
      isSearch: isSearch,
      isPassword: isPassword,
      onSubmit: () => state.submitSearch(),
    );
  }
}

class AcademicDesignSelect extends StatelessWidget {
  final AppState state;
  final String field;
  final DesignNode node;
  const AcademicDesignSelect({
    super.key,
    required this.state,
    required this.field,
    required this.node,
  });

  @override
  Widget build(BuildContext context) {
    final department = field == 'department_code';
    final options = department
        ? {
            for (final option in AcademicOptions.departments)
              option['code']!: option['name']!,
          }
        : {for (final year in AcademicOptions.years) year: year};
    if (field == 'year') {
      options
        ..clear()
        ..[''] = 'Semua angkatan'
        ..addAll({for (final year in state.directoryYears) year: year});
    }
    final selected = state.value(field);
    final validSelection = options.containsKey(selected) ? selected : null;
    final label = department
        ? 'Prodi / jurusan'
        : field == 'graduation_year'
        ? 'Tahun lulus'
        : 'Tahun angkatan';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xffbec8cf)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          key: ValueKey('${state.screen}:$field'),
          value: validSelection,
          isExpanded: true,
          hint: Text(
            selected.isEmpty ? 'Pilih ${label.toLowerCase()}' : selected,
          ),
          icon: const Icon(Icons.keyboard_arrow_down, size: 20),
          style: const TextStyle(
            fontFamily: 'WorkSans',
            fontSize: 14,
            color: Color(0xff191c1d),
          ),
          items: options.entries
              .map(
                (option) => DropdownMenuItem(
                  value: option.key,
                  child: Text(option.value),
                ),
              )
              .toList(),
          onChanged: state.busy
              ? null
              : (value) {
                  if (value == null) return;
                  state.field(field, value);
                  state.update();
                },
        ),
      ),
    );
  }
}

class NativeDesignInput extends StatefulWidget {
  final DesignNode node;
  final AppState state;
  final String field;
  final bool isSearch, isPassword;
  final VoidCallback onSubmit;
  const NativeDesignInput({
    super.key,
    required this.node,
    required this.state,
    required this.field,
    required this.isSearch,
    required this.isPassword,
    required this.onSubmit,
  });
  @override
  State<NativeDesignInput> createState() => _NativeDesignInputState();
}

class _NativeDesignInputState extends State<NativeDesignInput> {
  late final TextEditingController controller;
  bool reveal = false;
  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: widget.state.value(widget.field));
  }

  @override
  void didUpdateWidget(NativeDesignInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.state.value(widget.field);
    if (controller.text != value) {
      controller.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.node;
    final multi = n.name == 'div.textarea';
    final hint =
        const <String, String>{
          'full_name': 'Nama lengkap',
          'phone': 'Nomor telepon',
          'city': 'Domisili',
          'bio': 'Ceritakan tentang dirimu',
          'skills': 'Flutter, SQL, …',
        }[widget.field] ??
        n.plainText.replaceAll('\n', ' ');
    final decorations = <({DesignNode node, double x, double y})>[];
    ({DesignNode node, double x, double y})? textSlot;
    void collect(DesignNode item, double x, double y) {
      final dx = x + item.x, dy = y + item.y;
      if (item.values['asset'] != null) {
        decorations.add((node: item, x: dx, y: dy));
      }
      if (item.text != null && textSlot == null) {
        textSlot = (node: item, x: dx, y: dy);
      }
      for (final c in item.children) {
        collect(c, dx, dy);
      }
    }

    for (final c in n.children) {
      collect(c, 0, 0);
    }
    final pad = textSlot?.x ?? 15.0;
    final eye = widget.isPassword && decorations.isNotEmpty
        ? decorations.last
        : null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xffbec8cf)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          for (final d in decorations)
            Positioned(
              left: d.x,
              top: d.y,
              width: d.node.width,
              height: d.node.height,
              child: SvgPicture.asset(
                d.node.values['asset'],
                fit: BoxFit.contain,
              ),
            ),
          Positioned.fill(
            child: TextField(
              controller: controller,
              enabled: !widget.state.busy,
              maxLength: widget.field == 'bio' ? 200 : null,
              inputFormatters:
                  widget.state.screen == 'AUTH-09' &&
                      widget.field == 'graduation_year'
                  ? [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ]
                  : null,
              obscureText: widget.isPassword && !reveal,
              maxLines: multi ? null : 1,
              minLines: multi ? 3 : 1,
              keyboardType: widget.isPassword
                  ? TextInputType.visiblePassword
                  : widget.field == 'email'
                  ? TextInputType.emailAddress
                  : widget.field.contains('year') || widget.field == 'nrp'
                  ? TextInputType.number
                  : widget.field == 'phone'
                  ? TextInputType.phone
                  : multi
                  ? TextInputType.multiline
                  : TextInputType.text,
              textInputAction: widget.isSearch
                  ? TextInputAction.search
                  : multi
                  ? TextInputAction.newline
                  : TextInputAction.next,
              autofillHints: widget.field == 'email'
                  ? [AutofillHints.email]
                  : widget.isPassword
                  ? [AutofillHints.password]
                  : null,
              style: const TextStyle(
                fontFamily: 'WorkSans',
                fontSize: 14,
                color: Color(0xff191c1d),
              ),
              decoration: InputDecoration(
                isDense: true,
                counterText: '',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 14,
                  color: Color(textSlot?.node.values['color'] ?? 0xff8a949a),
                ),
                contentPadding: EdgeInsets.fromLTRB(
                  pad,
                  multi ? 12 : 15,
                  widget.isPassword ? 44 : 14,
                  12,
                ),
              ),
              onChanged: (v) {
                widget.state.field(widget.field, v);
                if (widget.field == 'bio' ||
                    (widget.state.screen == 'AUTH-10' &&
                        widget.field == 'password')) {
                  widget.state.update();
                }
                if (widget.isSearch) widget.state.search(v);
              },
              onSubmitted: (_) {
                if (widget.isSearch) widget.onSubmit();
              },
            ),
          ),
          if (widget.isPassword && eye != null)
            Positioned(
              left: eye.x - 10,
              top: 0,
              bottom: 0,
              width: 38,
              child: Semantics(
                button: true,
                label: reveal
                    ? 'Sembunyikan kata sandi'
                    : 'Tampilkan kata sandi',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => reveal = !reveal),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Perubahan 15 Des: label jadwal mentoring, mis. "Sab, 22 Nov · 10.00".
String mentoringSlotLabel(DateTime value) {
  const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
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
  final d = value.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${days[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} · '
      '${two(d.hour)}.${two(d.minute)}';
}
