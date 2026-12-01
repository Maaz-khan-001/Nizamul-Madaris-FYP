import 'package:flutter/material.dart';

class FeeExportService {
  const FeeExportService._();

  static Future<void> printReceipt(
    BuildContext context, {
    required String receiptNumber,
    int? receiptSerial,
    required String studentName,
    String? studentCode,
    String? guardianName,
    required String feeTypes,
    required double amountPkr,
    required String paidOn,
    required String method,
    String? referenceNumber,
    String? institutionName,
    bool isPaid = true,
  }) async {}
}
