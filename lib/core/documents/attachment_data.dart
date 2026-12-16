import 'package:flutter/services.dart';

import '../services/progress_repository.dart';
import 'attachment_viewer.dart';

Future<Uint8List> assetBytes(String path) async {
  final data = await rootBundle.load(path);
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}

Future<Attachment> samplePdf(String base, String filename) async {
  return Attachment(
    filename,
    await assetBytes('$base.pdf'),
    preview: await assetBytes('$base.png'),
  );
}

extension AttachmentData on KoneksiRepository {
  Future<Attachment> sampleCv(JsonRow person) {
    final key = person['_sample'];
    final name = person['full_name'].toString().replaceAll(' ', '_');
    return samplePdf('assets/samples/$key-cv', 'CV_$name.pdf');
  }

  Future<Attachment> storedAttachment(
    String bucket,
    String path,
    String? name,
  ) async {
    if (path.isEmpty) throw StateError('Lokasi dokumen belum tersedia.');
    final bytes = demo
        ? memoryFiles[path]
        : await client!.storage.from(actualBucket(bucket)).download(path);
    if (bytes == null || bytes.isEmpty) {
      throw StateError('Dokumen tidak tersedia atau tidak dapat diakses.');
    }
    return Attachment(
      name == null || name.trim().isEmpty ? path.split('/').last : name,
      bytes,
    );
  }
}
