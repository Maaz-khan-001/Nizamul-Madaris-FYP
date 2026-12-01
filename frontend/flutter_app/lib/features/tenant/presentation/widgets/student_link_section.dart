import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/urdu_error_message.dart';
import '../../../../localization/app_strings.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/module2_dto.dart';
import '../providers/module2_notifier.dart';

class StudentLinkSection extends ConsumerWidget {
  const StudentLinkSection({
    super.key,
    required this.student,
    required this.canEdit,
  });

  final StudentDto student;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final linked = student.linkedUserId != null;
    final requests = ref.watch(studentLinkRequestsProvider(student.id));
    final pending = requests.asData?.value
        .where((r) => r.isPending)
        .firstOrNull;
    final former =
        student.enrollmentStatus == 'withdrawn' ||
        student.enrollmentStatus == 'graduated';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.studentLinkTitle.en.toUpperCase(),
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            AppStrings.studentLinkTitle.ur,
            textDirection: TextDirection.rtl,
            style: AppTypography.urduLabel,
          ),
          const SizedBox(height: AppSpacing.s3),
          if (linked)
            AppStatusBadge(
              label: AppStrings.studentLinkLinked.en,
              type: BadgeType.success,
            )
          else if (pending != null) ...[
            AppStatusBadge(
              label: AppStrings.studentLinkWaiting.en,
              type: BadgeType.warning,
            ),
            if (canEdit) ...[
              const SizedBox(height: AppSpacing.s3),
              AppOutlineButton(
                key: const ValueKey('link-cancel'),
                label: AppStrings.studentLinkCancel.en,
                isSmall: true,
                onPressed: () async {
                  try {
                    await ref
                        .read(module2RepositoryProvider)
                        .cancelStudentLinkRequest(pending.id);
                    ref.invalidate(studentLinkRequestsProvider(student.id));
                    if (context.mounted) {
                      AppToast.show(
                        context,
                        AppStrings.studentLinkCancelled.ur,
                        type: ToastType.success,
                        textDirection: TextDirection.rtl,
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      AppToast.show(
                        context,
                        urduErrorMessage(e),
                        type: ToastType.error,
                        textDirection: TextDirection.rtl,
                      );
                    }
                  }
                },
              ),
            ],
          ] else ...[
            Text(
              AppStrings.studentLinkHelp.ur,
              textDirection: TextDirection.rtl,
              style: AppTypography.urduBody.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (canEdit && !former) ...[
              const SizedBox(height: AppSpacing.s3),
              AppOutlineButton(
                key: const ValueKey('link-search'),
                label: AppStrings.studentLinkTitle.en,
                icon: const Icon(Icons.link_rounded, size: 18),
                onPressed: () async {
                  final sent = await showStudentAccountSearchSheet(
                    context,
                    studentId: student.id,
                  );
                  if (sent == true) {
                    ref.invalidate(studentLinkRequestsProvider(student.id));
                  }
                },
              ),
            ],
          ],
        ],
      ),
    );
  }
}

Future<bool?> showStudentAccountSearchSheet(
  BuildContext context, {
  required String studentId,
}) {
  return Future.value();
}

class _AccountSearchSheet extends ConsumerStatefulWidget {
  const _AccountSearchSheet({required this.studentId});

  final String studentId;

  @override
  ConsumerState<_AccountSearchSheet> createState() =>
      _AccountSearchSheetState();
}

class _AccountSearchSheetState extends ConsumerState<_AccountSearchSheet> {
  final _query = TextEditingController();
  List<StudentAccountSearchResultDto>? _results;
  StudentAccountSearchResultDto? _picked;
  bool _busy = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {}

  Future<void> _send(StudentAccountSearchResultDto account) async {}

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.s4,
        end: AppSpacing.s4,
        top: AppSpacing.s4,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.s4,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.studentLinkTitle.en, style: AppTypography.h5),
            Text(
              AppStrings.studentLinkHelp.ur,
              textDirection: TextDirection.rtl,
              style: AppTypography.urduBody,
            ),
            const SizedBox(height: AppSpacing.s3),
            if (picked == null) ...[
              TextField(
                key: const ValueKey('link-query'),
                controller: _query,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                decoration: InputDecoration(
                  hintText: AppStrings.studentLinkSearchHint.en,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search_rounded),
                    onPressed: _busy ? null : _search,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              if (_busy) const LinearProgressIndicator(),
              if (_results != null && _results!.isEmpty)
                Text(
                  AppStrings.studentLinkNoResults.ur,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.urduBody,
                ),
              ...?_results?.map(
                (a) => Card(
                  child: ListTile(
                    title: Text(a.fullName),
                    subtitle: Text(
                      [
                        a.publicId,
                        if (a.alreadyLinked) AppStrings.studentLinkAlready.en,
                      ].join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: a.alreadyLinked
                        ? null
                        : () => setState(() => _picked = a),
                  ),
                ),
              ),
            ] else ...[
              Text(picked.fullName, style: AppTypography.h5),
              if (picked.fullNameUr.isNotEmpty)
                Text(
                  picked.fullNameUr,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.urduBody,
                ),
              const SizedBox(height: AppSpacing.s2),
              Text('ID: ${picked.publicId}', style: AppTypography.bodySmall),
              const SizedBox(height: AppSpacing.s4),
              AppPrimaryButton(
                key: const ValueKey('link-send'),
                label: AppStrings.studentLinkSend.en,
                isLoading: _busy,
                onPressed: () => _send(picked),
              ),
              const SizedBox(height: AppSpacing.s2),
              AppOutlineButton(
                label: 'Back',
                onPressed: () => setState(() => _picked = null),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
