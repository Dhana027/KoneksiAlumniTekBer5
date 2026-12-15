import 'dart:convert';

import 'package:flutter/material.dart';

import '../documents/attachment_viewer.dart';

Widget designImage(String source, {BoxFit fit = BoxFit.cover}) {
  Widget failed() => const ColoredBox(
    color: Color(0xffedf1f4),
    child: Center(
      child: Icon(Icons.image_not_supported_outlined, color: Color(0xff6e797f)),
    ),
  );
  try {
    if (source.startsWith('data:')) {
      return Image.memory(
        base64Decode(source.split(',').last),
        fit: fit,
        errorBuilder: (_, e, st) => failed(),
      );
    }
    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        fit: fit,
        errorBuilder: (_, e, st) => failed(),
      );
    }
    return Image.network(
      source,
      fit: fit,
      errorBuilder: (_, e, st) => failed(),
    );
  } catch (_) {
    return failed();
  }
}

class DesignGallery extends StatefulWidget {
  final List<String> images;
  final ValueChanged<int> onOpen;
  const DesignGallery({super.key, required this.images, required this.onOpen});
  @override
  State<DesignGallery> createState() => _DesignGalleryState();
}

class _DesignGalleryState extends State<DesignGallery> {
  int index = 0;
  @override
  void didUpdateWidget(DesignGallery old) {
    super.didUpdateWidget(old);
    // PageView memakai key dari daftar gambar, jadi halaman kembali ke awal
    // saat daftar berubah; penunjuk 1/N harus ikut kembali.
    if (old.images.join('|') != widget.images.join('|') ||
        index >= widget.images.length) {
      index = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return const ColoredBox(
        color: Color(0xffedf1f4),
        child: Center(
          child: Text(
            'Belum ada gambar',
            style: TextStyle(color: Color(0xff6e797f), fontSize: 13),
          ),
        ),
      );
    }
    return Stack(
      children: [
        Positioned.fill(
          child: PageView.builder(
            key: ValueKey(widget.images.join('|')),
            itemCount: widget.images.length,
            onPageChanged: (i) => setState(() => index = i),
            itemBuilder: (_, i) => GestureDetector(
              onTap: () => widget.onOpen(i),
              child: designImage(widget.images[i]),
            ),
          ),
        ),
        Positioned(
          right: 12,
          bottom: 12,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Text(
                '${index + 1}/${widget.images.length}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class MediaViewer extends StatefulWidget {
  final List<String> images;
  final int initial;
  final Future<Attachment> Function(int)? download;
  const MediaViewer({
    super.key,
    required this.images,
    this.initial = 0,
    this.download,
  });
  @override
  State<MediaViewer> createState() => _MediaViewerState();
}

class _MediaViewerState extends State<MediaViewer> {
  late int index;
  bool saving = false;
  Future<void> save() async {
    if (saving || widget.download == null) return;
    setState(() => saving = true);
    try {
      final file = await widget.download!(index);
      if (mounted) await saveAttachment(context, file.name, file.bytes);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gambar tidak dapat diunduh. Periksa akses file.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  late final PageController pages;
  @override
  void initState() {
    super.initState();
    index = widget.initial.clamp(0, widget.images.length - 1);
    pages = PageController(initialPage: index);
  }

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: SafeArea(
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Tutup foto',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
              Expanded(
                child: Text(
                  '${index + 1}/${widget.images.length}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              IconButton(
                tooltip: 'Unduh gambar',
                onPressed: saving || widget.download == null ? null : save,
                icon: Icon(
                  saving ? Icons.hourglass_empty : Icons.download_outlined,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Expanded(
            child: PageView.builder(
              controller: pages,
              itemCount: widget.images.length,
              onPageChanged: (i) => setState(() => index = i),
              itemBuilder: (_, i) => InteractiveViewer(
                child: Center(
                  child: designImage(widget.images[i], fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
