import 'package:flutter/material.dart';
import '../../../theme/app_theme_tokens.dart';
import '../ui/buttons.dart';
import '../../../shared/widgets/form_pickers.dart';

class SubjectResult {
  SubjectResult({
    required this.subjectId,
    required this.subjectName,
    required this.maxMarks,
    this.marksObtained,
  });

  final String subjectId;
  final String subjectName;
  final int maxMarks;
  int? marksObtained;

  double get percentage =>
      marksObtained == null ? 0 : (marksObtained! / maxMarks) * 100;

  String get grade {
    final p = percentage;
    if (p >= 90) return 'A+';
    if (p >= 80) return 'A';
    if (p >= 70) return 'B';
    if (p >= 60) return 'C';
    if (p >= 50) return 'D';
    return 'F';
  }
}

class StudentResultEntry {
  StudentResultEntry({
    required this.studentId,
    required this.studentName,
    required this.subjects,
  });

  final String studentId;
  final String studentName;
  final List<SubjectResult> subjects;

  int get total => subjects.fold(0, (s, r) => s + (r.marksObtained ?? 0));
  int get maxTotal => subjects.fold(0, (s, r) => s + r.maxMarks);
  double get totalPercentage => maxTotal == 0 ? 0 : (total / maxTotal) * 100;
}

class AppResultEntry extends StatefulWidget {
  const AppResultEntry({
    super.key,
    required this.entries,
    required this.onSubmit,
    required this.onLock,
    this.isSubmitting = false,
    this.isLocking = false,
  });

  final List<StudentResultEntry> entries;
  final void Function(List<StudentResultEntry>) onSubmit;
  final void Function(List<StudentResultEntry>) onLock;
  final bool isSubmitting;
  final bool isLocking;

  @override
  State<AppResultEntry> createState() => _AppResultEntryState();
}

class _AppResultEntryState extends State<AppResultEntry> {
  late final List<StudentResultEntry> _entries;

  @override
  void initState() {
    super.initState();
    _entries = widget.entries.map((e) {
      return StudentResultEntry(
        studentId: e.studentId,
        studentName: e.studentName,
        subjects: e.subjects
            .map(
              (s) => SubjectResult(
                subjectId: s.subjectId,
                subjectName: s.subjectName,
                maxMarks: s.maxMarks,
                marksObtained: s.marksObtained,
              ),
            )
            .toList(),
      );
    }).toList();
  }

  void _updateMarks(String studentId, String subjectId, int? marks) {
    setState(() {
      final student = _entries.firstWhere((e) => e.studentId == studentId);
      final subject = student.subjects.firstWhere(
        (s) => s.subjectId == subjectId,
      );
      subject.marksObtained = marks;
    });
  }

  Future<void> _confirmLock() async {
    final confirmed = await AppConfirmationDialog.show(
      context: context,
      title: 'Lock Results',
      description:
          'تمام طلبہ کے نتائج مستقل طور پر مقفل ہو جائیں گے۔ یہ عمل واپس نہیں ہو سکتا۔',
      confirmLabel: 'Lock',
      icon: Icons.lock_outline_rounded,
      isDangerous: true,
    );
    if (confirmed == true) widget.onLock(List.from(_entries));
  }

  @override
  Widget build(BuildContext context) {
    if (_entries.isEmpty) {
      return const Center(
        child: Text('No students', style: AppTypography.body),
      );
    }

    final subjects = _entries.first.subjects;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  AppColors.surfaceSunken,
                ),
                headingRowHeight: 48,
                dataRowMinHeight: 56,
                dataRowMaxHeight: 56,
                columnSpacing: AppSpacing.s4,
                columns: [
                  const DataColumn(
                    label: Text('Student', style: AppTypography.formLabel),
                  ),
                  ...subjects.map(
                    (s) => DataColumn(
                      label: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.subjectName, style: AppTypography.formLabel),
                          Text(
                            '/ ${s.maxMarks}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const DataColumn(
                    label: Text('Total', style: AppTypography.formLabel),
                  ),
                  const DataColumn(
                    label: Text('%', style: AppTypography.formLabel),
                  ),
                  const DataColumn(
                    label: Text('Grade', style: AppTypography.formLabel),
                  ),
                ],
                rows: _entries
                    .map(
                      (entry) => DataRow(
                        cells: [
                          DataCell(
                            Text(entry.studentName, style: AppTypography.body),
                          ),
                          ...entry.subjects.map(
                            (sub) => DataCell(
                              SizedBox(
                                width: 72,
                                child: TextFormField(
                                  initialValue: sub.marksObtained?.toString(),
                                  keyboardType: TextInputType.number,
                                  style: AppTypography.body,
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.s2,
                                      vertical: AppSpacing.s2,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.sm,
                                      ),
                                      borderSide: const BorderSide(
                                        color: AppColors.borderDefault,
                                      ),
                                    ),
                                  ),
                                  onChanged: (v) => _updateMarks(
                                    entry.studentId,
                                    sub.subjectId,
                                    int.tryParse(v),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${entry.total}/${entry.maxTotal}',
                              style: AppTypography.body.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${entry.totalPercentage.toStringAsFixed(1)}%',
                              style: AppTypography.body,
                            ),
                          ),
                          DataCell(
                            Text(
                              entry.subjects.isEmpty
                                  ? '-'
                                  : entry.subjects.first.grade,
                              style: AppTypography.body.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.all(AppSpacing.s4),
          decoration: const BoxDecoration(
            color: AppColors.surfaceDefault,
            border: Border(top: BorderSide(color: AppColors.borderDefault)),
          ),
          child: Row(
            children: [
              Expanded(
                child: AppPrimaryButton(
                  label: 'Save Results',
                  isLoading: widget.isSubmitting,
                  onPressed: () => widget.onSubmit(List.from(_entries)),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: AppDangerButton(
                  label: 'Submit & Lock',
                  isLoading: widget.isLocking,
                  onPressed: _confirmLock,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
