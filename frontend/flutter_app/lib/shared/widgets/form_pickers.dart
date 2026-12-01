import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

const financePeriodOptions = <(String, ({String en, String ur}))>[
  ('this_month', (en: 'This month', ur: 'اس مہینے')),
  ('this_year', (en: 'This year', ur: 'اس سال')),
];

class RegistrationDocumentTypeOption {
  const RegistrationDocumentTypeOption({
    required this.value,
    required this.label,
    required this.urduLabel,
  });

  final String value;
  final String label;
  final String urduLabel;
}

class RegistrationDocumentPicker extends StatelessWidget {
  const RegistrationDocumentPicker({
    super.key,
    required this.label,
    required this.urduLabel,
    required this.typeOptions,
    required this.onUpload,
    this.maxFilesReached = false,
  });

  final String label;
  final String urduLabel;
  final List<RegistrationDocumentTypeOption> typeOptions;
  final Future<bool> Function(PlatformFile file, String type) onUpload;
  final bool maxFilesReached;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class FinancePeriodPicker extends StatelessWidget {
  const FinancePeriodPicker({super.key, required this.value, this.onChanged});

  final String value;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class PaymentMethodPicker extends StatelessWidget {
  const PaymentMethodPicker({super.key, this.selectedMethod, this.onChanged});

  final Object? selectedMethod;
  final Function? onChanged;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class AppModalDialog extends StatelessWidget {
  const AppModalDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions = const <Widget>[],
  });

  final String title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) =>
      AlertDialog(title: Text(title), content: content, actions: actions);
}

class UploadLibraryDocumentSheet extends StatelessWidget {
  const UploadLibraryDocumentSheet({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  Color? backgroundColor,
}) async => null;

Future<dynamic> showAddDarjaModal(BuildContext context) async => null;

class AppConfirmationDialog {
  static Future<bool?> show({
    required BuildContext context,
    String? title,
    String? description,
    String? confirmLabel,
    IconData? icon,
    bool isDangerous = false,
  }) async => null;
}

class SetBudgetSheet {
  static Future<bool?> show(
    BuildContext context, {
    Object? defaultPeriodType,
    Object? defaultPeriodLabel,
    Object? existingBudget,
  }) async => null;
}

class AddIncomeSheet {
  static Future<bool?> show(
    BuildContext context, {
    Object? preselectedCategoryCode,
    Object? preselectedDonorId,
  }) async => null;
}

class AddExpenseSheet {
  static Future<bool?> show(BuildContext context) async => null;
}

class AddDonorSheet {
  static Future<bool?> show(
    BuildContext context, {
    Object? existingDonor,
  }) async => null;
}

class FinanceRecordVoidDialog {
  static Future<bool?> show(
    BuildContext context, {
    Object? recordId,
    Object? recordType,
    Object? amount,
    Object? categoryName,
    Object? recordedDate,
    Object? paymentMethod,
    Object? description,
    Object? createdBy,
  }) async => null;
}

class WhatsAppContactSheet {
  static Future<void> show(
    BuildContext context, {
    Object? contact,
    Object? studentName,
    Object? studentCode,
    Function? previewLoader,
    Function? smsSender,
  }) async {}
}

class ResultDetailModal {
  static Future<void> show(BuildContext context, {Object? result}) async {}
}

class AddDisciplineModal {
  static Future<bool?> show(BuildContext context, {Function? onSave}) async =>
      null;
}

class AddAchievementModal {
  static Future<bool?> show(BuildContext context, {Function? onSave}) async =>
      null;
}
