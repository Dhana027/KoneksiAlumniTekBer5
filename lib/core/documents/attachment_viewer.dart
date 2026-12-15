import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:xml/xml.dart';

class Attachment {
  final String name;
  final Uint8List bytes;
  final Uint8List? preview;
  const Attachment(this.name, this.bytes, {this.preview});
  String get extension => name.split('.').last.toLowerCase();
}

String downloadName(String value) {
  final safe = value
      .split(RegExp(r'[/\\]'))
      .last
      .replaceAll(RegExp(r'[<>:"|?*\x00-\x1f]'), '_')
      .trim();
  return safe.isEmpty || safe.startsWith('.') ? 'dokumen.bin' : safe;
}

Future<void> saveAttachment(
  BuildContext context,
  String name,
  Uint8List bytes,
) async {
  try {
    if (bytes.isEmpty) throw StateError('File kosong');
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Simpan dokumen',
      fileName: downloadName(name),
      bytes: bytes,
    );
    if (context.mounted && (kIsWeb || path != null)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 152),
            duration: const Duration(milliseconds: 1500),
            content: Text(kIsWeb ? 'Unduhan dimulai.' : 'File disimpan.'),
          ),
        );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('File tidak dapat disimpan. Coba pilih lokasi lain.'),
        ),
      );
    }
  }
}

String docxText(Uint8List bytes) {
  final file = ZipDecoder().decodeBytes(bytes).findFile('word/document.xml');
  if (file == null || file.size > 4 * 1024 * 1024) {
    throw const FormatException();
  }
  final xml = XmlDocument.parse(utf8.decode(file.content));
  final paragraphs = xml.descendants
      .whereType<XmlElement>()
      .where((e) => e.name.local == 'p')
      .map(
        (p) => p.descendants
            .whereType<XmlElement>()
            .where((e) => e.name.local == 't')
            .map((e) => e.innerText)
            .join()
            .trim(),
      )
      .where((p) => p.isNotEmpty)
      .join('\n\n');
  if (paragraphs.isEmpty) throw const FormatException();
  return paragraphs;
}

// Tata letak teks disederhanakan. Unduhan DOCX selalu memakai file asli.
Future<({Uint8List png, int end})> docxPage(String value, int number) async {
  const teal = Color(0xff006481);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawColor(Colors.white, BlendMode.src);
  canvas.drawRect(const Rect.fromLTWH(0, 0, 1080, 16), Paint()..color = teal);
  final header = TextPainter(
    text: TextSpan(
      text: 'KonekSI    /    PRATINJAU TEKS DOCX    /    $number',
      style: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 25,
        fontWeight: FontWeight.w600,
        color: teal,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: 936);
  header.paint(canvas, const Offset(72, 55));
  header.dispose();
  final content = TextPainter(
    text: TextSpan(
      text: value,
      style: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 28,
        height: 1.4,
        color: Color(0xff103649),
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 33,
  )..layout(maxWidth: 936);
  final end = content.didExceedMaxLines
      ? content
            .getLineBoundary(
              content.getPositionForOffset(Offset(0, content.height - 12)),
            )
            .end
      : value.length;
  content.paint(canvas, const Offset(72, 135));
  content.dispose();
  final picture = recorder.endRecording();
  final image = await picture.toImage(1080, 1528);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return (png: data!.buffer.asUint8List(), end: end);
}

// Cetak hanya informasi yang sudah terlihat pada profil.
Future<Uint8List> profilePng(Map<String, dynamic> profile) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const dark = Color(0xff103649), teal = Color(0xff006481);
  var y = 68.0;
  void line(
    String text,
    double size,
    FontWeight weight,
    Color color,
    double after,
  ) {
    if (text.trim().isEmpty) return;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'WorkSans',
          fontSize: size,
          height: 1.35,
          fontWeight: weight,
          color: color,
        ),
      ),
      maxLines: 15,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 936);
    painter.paint(canvas, Offset(72, y));
    y += painter.height + after;
    painter.dispose();
  }

  canvas.drawColor(Colors.white, BlendMode.src);
  canvas.drawRect(const Rect.fromLTWH(0, 0, 1080, 18), Paint()..color = teal);
  line(
    profile['_sample'] == null
        ? 'KonekSI    /    BIOGRAFI'
        : 'KonekSI    /    BIOGRAFI    /    DATA CONTOH',
    28,
    FontWeight.w700,
    teal,
    48,
  );
  line(
    profile['full_name']?.toString() ?? 'Anggota KonekSI',
    62,
    FontWeight.w700,
    dark,
    12,
  );
  final role = [
    profile['job_title'],
    profile['company'],
  ].whereType<String>().where((e) => e.trim().isNotEmpty).join('   ·   ');
  line(role, 33, FontWeight.w600, teal, 28);
  final info = [
    profile['city'],
    if (profile['entry_year'] != null) 'Angkatan ${profile['entry_year']}',
    if (profile['graduation_year'] != null &&
        profile['account_type'] == 'alumni')
      'Lulus ${profile['graduation_year']}',
  ].whereType<String>().where((e) => e.trim().isNotEmpty).join('   /   ');
  line(info, 28, FontWeight.w500, dark, 42);
  canvas.drawRect(
    Rect.fromLTWH(72, y, 936, 2),
    Paint()..color = const Color(0xffcee2eb),
  );
  y += 42;
  line(profile['bio']?.toString() ?? '', 36, FontWeight.w400, dark, 48);
  final skills = (profile['skills'] as List? ?? []).join('   ·   ');
  if (skills.isNotEmpty) {
    line('KEAHLIAN', 25, FontWeight.w700, teal, 10);
    line(skills, 30, FontWeight.w600, dark, 36);
  }
  line('KonekSI Alumni', 25, FontWeight.w600, teal, 60);
  final picture = recorder.endRecording();
  final image = await picture.toImage(1080, math.min(6000, y.ceil()));
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

class AttachmentViewer extends StatefulWidget {
  final Attachment file;
  const AttachmentViewer({super.key, required this.file});
  @override
  State<AttachmentViewer> createState() => _AttachmentViewerState();
}

class _AttachmentViewerState extends State<AttachmentViewer> {
  final pages = <Uint8List>[];
  String? text;
  bool loading = true, truncated = false;
  int index = 0;
  @override
  void initState() {
    super.initState();
    _render();
  }

  Future<void> _render() async {
    final f = widget.file;
    try {
      if (f.preview != null || ['png', 'jpg', 'jpeg'].contains(f.extension)) {
        pages.add(f.preview ?? f.bytes);
      } else if (f.extension == 'pdf') {
        await for (final page in Printing.raster(
          f.bytes,
          dpi: 126,
        ).timeout(const Duration(seconds: 20))) {
          if (!mounted) return;
          if (pages.length == 10) {
            truncated = true;
            break;
          }
          final png = await page.toPng();
          if (!mounted) return;
          setState(() => pages.add(png));
        }
      } else if (f.extension == 'docx') {
        text = await compute(docxText, f.bytes);
        var remaining = text!;
        while (mounted && remaining.isNotEmpty && pages.length < 10) {
          final page = await docxPage(remaining, pages.length + 1);
          if (!mounted) return;
          setState(() => pages.add(page.png));
          if (page.end <= 0) break;
          remaining = remaining.substring(page.end).trimLeft();
        }
        truncated = remaining.isNotEmpty;
      }
    } catch (_) {
      // File asli tetap dapat diunduh jika format pratinjau tidak didukung.
      truncated = pages.isNotEmpty;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final file = widget.file;
    final hasPreview = pages.isNotEmpty;
    final stem = file.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
    return Scaffold(
      backgroundColor: const Color(0xffeef3f6),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Tutup pratinjau',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          file.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (loading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: hasPreview
                      ? InteractiveViewer(
                          key: ValueKey(index),
                          maxScale: 5,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Image.memory(
                              pages[index],
                              fit: BoxFit.contain,
                              errorBuilder: (_, e, st) => const Center(
                                child: Text('Gambar tidak dapat ditampilkan.'),
                              ),
                            ),
                          ),
                        )
                      : text != null
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.all(22),
                          child: Card(
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(22),
                              child: SelectableText(
                                text!,
                                style: const TextStyle(height: 1.55),
                              ),
                            ),
                          ),
                        )
                      : loading
                      ? const CircularProgressIndicator()
                      : const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Pratinjau tidak tersedia. Unduh file asli untuk membukanya.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                ),
              ),
            ),
            if (text != null)
              const Text(
                'Pratinjau teks DOCX · Tata letak asli tersedia di file unduhan.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            if (truncated)
              const Text('Pratinjau terbatas. Unduh file untuk semua halaman.'),
            if (pages.length > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Sebelumnya',
                    onPressed: index > 0 ? () => setState(() => index--) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('Halaman ${index + 1} dari ${pages.length}'),
                  IconButton(
                    tooltip: 'Berikutnya',
                    onPressed: index < pages.length - 1
                        ? () => setState(() => index++)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  if (hasPreview && ['pdf', 'docx'].contains(file.extension))
                    OutlinedButton.icon(
                      icon: const Icon(Icons.image_outlined, size: 18),
                      onPressed: () => saveAttachment(
                        context,
                        '${stem}_${index + 1}.png',
                        pages[index],
                      ),
                      label: const Text('Simpan PNG'),
                    ),
                  FilledButton.icon(
                    icon: const Icon(Icons.download, size: 19),
                    onPressed: () =>
                        saveAttachment(context, file.name, file.bytes),
                    label: Text('Unduh ${file.extension.toUpperCase()}'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
