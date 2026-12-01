import 'package:flutter/material.dart';

import '../../data/models/exam_dto.dart';

class ExamExportService {
  static Future<void> printTimetable(
    BuildContext context,
    ExamDto exam,
    String institutionNameEn,
    String institutionNameUr,
  ) async {}

  static Future<void> downloadTimetablePdf(
    BuildContext context,
    ExamDto exam,
    String institutionNameEn,
    String institutionNameUr,
  ) async {}
}
