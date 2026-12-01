import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';

ImageProvider<Object>? platformFileImageProvider(PlatformFile? file) {
  final bytes = file?.bytes;
  if (bytes != null) return MemoryImage(bytes);
  final path = file?.path;
  return path == null || path.isEmpty ? null : FileImage(File(path));
}
