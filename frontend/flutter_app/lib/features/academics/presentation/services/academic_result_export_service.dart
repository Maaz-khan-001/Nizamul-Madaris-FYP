import 'package:flutter/material.dart';

import '../../data/models/academic_dto.dart';

class AcademicResultExportService {
  static Future<void> printGazette(
    BuildContext context,
    AcademicResultSubmissionDto submission,
  ) async {}

  static Future<void> downloadGazettePdf(
    BuildContext context,
    AcademicResultSubmissionDto submission,
  ) async {}

  static Future<void> previewStudentCards(
    BuildContext context,
    AcademicResultSubmissionDto submission, {
    List<AcademicResultEntryDto>? entries,
    String? institutionName,
  }) async {}

  static Future<void> printStudentCards(
    BuildContext context,
    AcademicResultSubmissionDto submission, {
    List<AcademicResultEntryDto>? entries,
    String? institutionName,
  }) async {}

  static Future<void> downloadStudentCards(
    BuildContext context,
    AcademicResultSubmissionDto submission, {
    List<AcademicResultEntryDto>? entries,
    String? institutionName,
  }) async {}

  static Future<void> exportMarksCsv(
    BuildContext context,
    AcademicResultSubmissionDto submission,
  ) async {}
}
