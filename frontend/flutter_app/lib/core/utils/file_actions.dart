import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

class FileActions {
  FileActions._();

  static const int maxDownloadBytes = 26 * 1024 * 1024;

  static String safeFileName(String raw) {
    return '';
  }

  @visibleForTesting
  static Future<OpenResult> Function(String path) opener = (path) =>
      OpenFilex.open(path);

  @visibleForTesting
  static Future<Uint8List> Function(String url) fetcher = _fetchBytes;

  @visibleForTesting
  static Future<Directory> Function() tempDirectory = getTemporaryDirectory;

  static Future<Uint8List> _fetchBytes(String url) async {
    throw UnimplementedError();
  }

  static Future<bool> view(String url, {String? fileName}) async {
    return false;
  }

  static Future<String?> download(
    Uint8List bytes,
    String fileName, {
    List<String>? allowedExtensions,
  }) {
    return Future.value(null);
  }

  static Future<String?> downloadFromUrl(String url, String fileName) async {
    final bytes = await fetcher(url);
    return download(bytes, fileName);
  }

  static Future<void> share(
    Uint8List bytes,
    String fileName, {
    String? mimeType,
    String? text,
  }) async {}

  static Future<void> print(Uint8List bytes, String name) async {
    await Printing.layoutPdf(onLayout: (_) async => bytes, name: name);
  }
}
