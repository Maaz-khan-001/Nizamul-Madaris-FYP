import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';

ImageProvider<Object>? platformFileImageProvider(PlatformFile? file) {
  final bytes = file?.bytes;
  return bytes == null ? null : MemoryImage(bytes);
}
