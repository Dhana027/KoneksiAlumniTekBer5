import 'package:flutter/services.dart';

import '../services/progress_repository.dart';
import 'attachment_viewer.dart';

Future<Uint8List> assetBytes(String path) async {
  final data = await rootBundle.load(path);
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}

extension AttachmentData on KoneksiRepository {
  Future<Attachment> sampleCv(JsonRow person) async {
    final key = person['_sample'];
    final base = 'assets/samples/$key-cv';
    return Attachment(
      "CV_${person['full_name'].toString().replaceAll(' ', '_')}.pdf",
      await assetBytes('$base.pdf'),
      preview: await assetBytes('$base.png'),
    );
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
