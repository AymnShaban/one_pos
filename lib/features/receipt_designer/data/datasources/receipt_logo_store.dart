import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class ReceiptLogoStore {
  ReceiptLogoStore({
    ImagePicker? picker,
    Future<Directory> Function()? baseDirectory,
  }) : _picker = picker ?? ImagePicker(),
       _baseDirectory = baseDirectory ?? getApplicationSupportDirectory;

  final ImagePicker _picker;
  final Future<Directory> Function() _baseDirectory;

  static const double maxLogoWidthPx = 800;
  static const String folder = 'receipt_logo';

  Future<String?> pickAndStore() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: maxLogoWidthPx,
      imageQuality: 90,
    );
    if (picked == null) return null;
    return store(File(picked.path));
  }

  static const int keep = 5;

  static bool isStored(String path) {
    final p = path.replaceAll(r'\', '/');
    return p.contains('/$folder/');
  }

  Future<String?> adopt(String path) async {
    if (path.isEmpty || isStored(path)) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    return store(file);
  }

  Future<String> store(File source) async {
    final dir = Directory('${(await _baseDirectory()).path}/$folder');
    await dir.create(recursive: true);
    final dot = source.path.lastIndexOf('.');
    final ext = dot > source.path.lastIndexOf(Platform.pathSeparator) && dot > 0
        ? source.path.substring(dot)
        : '.png';
    final target = File(
      '${dir.path}/logo_${DateTime.now().microsecondsSinceEpoch}$ext',
    );
    await source.copy(target.path);
    final files = await dir.list().where((e) => e is File).cast<File>().toList()
      ..sort((a, b) => b.path.compareTo(a.path));
    for (final old in files.skip(keep)) {
      try {
        await old.delete();
      } catch (_) {}
    }
    return target.path;
  }
}
