import 'dart:typed_data';

enum AppImageType {
  asset,
  file,
  memory,
}

class AppImage {
  final AppImageType type;
  final String? path;
  final Uint8List? bytes;

  const AppImage.asset(this.path)
      : type = AppImageType.asset,
        bytes = null;

  const AppImage.file(this.path)
      : type = AppImageType.file,
        bytes = null;

  const AppImage.memory(this.bytes)
      : type = AppImageType.memory,
        path = null;

  bool get isEmpty => (path == null || path!.isEmpty) && (bytes == null || bytes!.isEmpty);
  bool get isNotEmpty => !isEmpty;
}
