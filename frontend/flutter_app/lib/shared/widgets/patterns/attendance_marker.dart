import 'package:flutter/material.dart';
import '../../../theme/app_theme_tokens.dart';
import '../ui/buttons.dart';

enum AttendanceStatus { present, absent, leave }

class AttendanceRecord {
  AttendanceRecord({
    required this.id,
    required this.name,
    this.status = AttendanceStatus.present,
  });

  final String id;
  final String name;
  AttendanceStatus status;
}

class AppAttendanceMarker extends StatefulWidget {
  const AppAttendanceMarker({
    super.key,
    required this.records,
    required this.onSubmit,
    this.selectedDate,
    this.onDateChanged,
    this.isSubmitting = false,
  });

  final List<AttendanceRecord> records;
  final void Function(List<AttendanceRecord>) onSubmit;
  final DateTime? selectedDate;
  final ValueChanged<DateTime>? onDateChanged;
  final bool isSubmitting;

  @override
  State<AppAttendanceMarker> createState() => _AppAttendanceMarkerState();
}

class _AppAttendanceMarkerState extends State<AppAttendanceMarker> {
  late final List<AttendanceRecord> _records;

  @override
  void initState() {
    super.initState();
    _records = List.from(widget.records);
  }

  void _setStatus(String id, AttendanceStatus status) {
    setState(() {
      final idx = _records.indexWhere((r) => r.id == id);
      if (idx != -1) _records[idx].status = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.s2),
              Text(
                _formatDate(widget.selectedDate ?? DateTime.now()),
                style: AppTypography.body,
              ),
              const Spacer(),
              TextButton(
                onPressed: () async {
                  final picked = await Future<dynamic>.value();
                  if (picked != null) widget.onDateChanged?.call(picked);
                },
                child: const Text('Change'),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.borderDefault),

        Expanded(
          child: ListView.separated(
            itemCount: _records.length,
            separatorBuilder: (context, index) =>
                const Divider(height: 1, color: AppColors.borderDefault),
            itemBuilder: (_, i) => _AttendanceRow(
              record: _records[i],
              onChanged: (status) => _setStatus(_records[i].id, status),
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.all(AppSpacing.s4),
          decoration: BoxDecoration(
            color: AppColors.surfaceDefault,
            border: const Border(
              top: BorderSide(color: AppColors.borderDefault),
            ),
          ),
          child: AppPrimaryButton(
            label: 'Submit Attendance',
            isLoading: widget.isSubmitting,
            onPressed: () => widget.onSubmit(List.from(_records)),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class _AttendanceRow extends StatelessWidget {
  const _AttendanceRow({required this.record, required this.onChanged});

  final AttendanceRecord record;
  final ValueChanged<AttendanceStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      child: Row(
        children: [
          Expanded(child: Text(record.name, style: AppTypography.body)),
          _ThreeWayControl(value: record.status, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ThreeWayControl extends StatelessWidget {
  const _ThreeWayControl({required this.value, required this.onChanged});

  final AttendanceStatus value;
  final ValueChanged<AttendanceStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Segment(
          label: 'P',
          color: AppColors.success,
          isSelected: value == AttendanceStatus.present,
          onTap: () => onChanged(AttendanceStatus.present),
        ),
        _Segment(
          label: 'A',
          color: AppColors.error,
          isSelected: value == AttendanceStatus.absent,
          onTap: () => onChanged(AttendanceStatus.absent),
        ),
        _Segment(
          label: 'L',
          color: AppColors.warning,
          isSelected: value == AttendanceStatus.leave,
          onTap: () => onChanged(AttendanceStatus.leave),
        ),
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        margin: const EdgeInsets.only(left: AppSpacing.s1),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.surfaceSunken,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: isSelected ? color : AppColors.borderDefault,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTypography.formLabel.copyWith(
              color: isSelected
                  ? AppColors.textInverse
                  : AppColors.textTertiary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
