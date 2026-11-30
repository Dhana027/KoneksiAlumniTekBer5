import 'package:image_picker/image_picker.dart';

import '../models/portfolio_draft.dart';

class PortfolioPickResult {
  final List<PortfolioImageUpload> images;
  final String? problem;

  const PortfolioPickResult({required this.images, this.problem});
}

class PortfolioImagePicker {
  static const int maxImageBytes = 5 * 1024 * 1024;

  final ImagePicker _picker;

  PortfolioImagePicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  Future<PortfolioPickResult> pickImages({required int maxCount}) async {
    final List<XFile> files;
    if (maxCount <= 1) {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      files = file == null ? const [] : [file];
    } else {
      files = await _picker.pickMultiImage();
    }

    final images = <PortfolioImageUpload>[];
    String? problem;

    for (final file in files) {
      if (images.length >= maxCount) {
        problem = 'Maksimal $maxCount gambar.';
        break;
      }

      final mimeType = _mimeTypeOf(file.name);
      if (mimeType == null) {
        problem = 'Hanya gambar JPG atau PNG yang dapat diunggah.';
        continue;
      }

      final bytes = await file.readAsBytes();
      if (bytes.length > maxImageBytes) {
        problem = 'Ukuran gambar maksimal 5 MB.';
        continue;
      }

      images.add(PortfolioImageUpload(
        fileName: file.name,
        bytes: bytes,
        mimeType: mimeType,
      ));
    }

    return PortfolioPickResult(images: images, problem: problem);
  }

  String? _mimeTypeOf(String fileName) {
    final name = fileName.toLowerCase();
    if (name.endsWith('.jpg') || name.endsWith('.jpeg')) return 'image/jpeg';
    if (name.endsWith('.png')) return 'image/png';
    return null;
  }
}
