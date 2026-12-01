import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/teacher_dto.dart';
import '../providers/teacher_providers.dart';
import '../widgets/credential_status_badge.dart';
import '../widgets/teacher_subpage_header.dart';

class TeacherCredentialsScreen extends ConsumerStatefulWidget {
  const TeacherCredentialsScreen({super.key});

  @override
  ConsumerState<TeacherCredentialsScreen> createState() =>
      _TeacherCredentialsScreenState();
}

class _TeacherCredentialsScreenState
    extends ConsumerState<TeacherCredentialsScreen> {
  final _titleCtrl = TextEditingController();

  final Map<String, String> _credentialTypeLabels = {
    'degree': 'Degree / Sanad (شہادت العالمین / ڈگری)',
    'certificate': 'Certificate (سند / سرٹیفکیٹ)',
    'ijazah': 'Ijazah (اجازت نامہ)',
    'other': 'Other Document (دیگر دستاویز)',
  };

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _showUploadDialog(TeacherProfileDto profile) {}

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(teacherProfileProvider);

    return TeacherSubpageScaffold(
      header: const TeacherSubpageHeader(
        fallbackRoute: Routes.teacherProfile,
        titleEn: 'Credentials',
        titleUr: 'اسناد',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: profileAsync.when(
          data: (profile) {
            final credentials = profile?.credentials ?? [];
            final isLocked = profile?.isUpdateLocked ?? false;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCanvas,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.borderDefault),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: AppSpacing.s2,
                        runSpacing: AppSpacing.s2,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s3,
                              vertical: AppSpacing.s1,
                            ),
                            decoration: BoxDecoration(
                              color: profile?.status == 'approved'
                                  ? AppColors.successSubtle
                                  : AppColors.warningSubtle,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: Text(
                              profile?.status == 'approved'
                                  ? 'Identity Verified ✓'
                                  : 'Pending Verification',
                              style: AppTypography.caption.copyWith(
                                color: profile?.status == 'approved'
                                    ? AppColors.success
                                    : AppColors.warning,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            '${credentials.length} Document(s)',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text('Credential Verification', style: AppTypography.h2),
                      Text(
                        'اسناد و تصدیق کی حالت',
                        style: AppTypography.h4.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'پلیٹ فارم کی تصدیق کے لیے جمع کرائے گئے سرکاری ڈگری سرٹیفکیٹس اور اجازت نامے۔',
                        style: AppTypography.urduLabel.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      const SizedBox(height: AppSpacing.s4),

                      if (isLocked &&
                          profile != null &&
                          profile.nextUpdateAllowedAt != null) ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.s3),
                          decoration: BoxDecoration(
                            color: AppColors.warningSubtle,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: AppColors.warning.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.timer_outlined,
                                color: AppColors.warning,
                                size: 18,
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              Expanded(
                                child: Text(
                                  'اگلی تصدیقی اسناد کی اپ ڈیٹ ${AppDateFormatter.formatDate(profile.nextUpdateAllowedAt!)} کے بعد ممکن ہوگی (ہر 3 ماہ میں ایک بار)۔',
                                  textDirection: TextDirection.rtl,
                                  style: AppTypography.urduLabel.copyWith(
                                    color: AppColors.warning,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                      ],

                      ElevatedButton(
                        onPressed: isLocked || profile == null
                            ? null
                            : () => _showUploadDialog(profile),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.upload_file),
                            SizedBox(width: AppSpacing.s2),
                            Flexible(
                              child: Text(
                                'Upload New Credential Version',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s6),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Credential History', style: AppTypography.h4),
                    Text(
                      'تمام اسناد',
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: AppTypography.urduLabel.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s3),

                if (credentials.isEmpty)
                  AppCard(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s6),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.school_outlined,
                              size: 48,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            Text(
                              'No credential documents uploaded yet.',
                              style: AppTypography.body,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s1),
                            Text(
                              'ابھی تک کوئی سند اپ لوڈ نہیں کی گئی۔',
                              style: AppTypography.urduLabel.copyWith(
                                color: AppColors.primary,
                              ),
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              'Click "Upload New Credential Version" above to submit your degrees.',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: credentials.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.s4),
                    itemBuilder: (ctx, idx) {
                      final cred = credentials[idx];
                      return AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: AppSpacing.s2,
                              runSpacing: AppSpacing.s2,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s3,
                                    vertical: AppSpacing.s1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySubtle,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                  ),
                                  child: Text(
                                    'Version ${cred.versionNumber}',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                CredentialStatusBadge(status: cred.status),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            Text(
                              cred.title.isNotEmpty
                                  ? cred.title
                                  : _credentialTypeLabels[cred
                                            .credentialType] ??
                                        cred.credentialType,
                              style: AppTypography.h4,
                            ),
                            const SizedBox(height: AppSpacing.s1),
                            Text(
                              'Type: ${cred.credentialType.toUpperCase()}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (cred.originalFilename != null) ...[
                              const SizedBox(height: AppSpacing.s2),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.description_outlined,
                                    size: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: AppSpacing.s1),
                                  Expanded(
                                    child: Text(
                                      cred.originalFilename!,
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (cred.reviewNotes != null &&
                                cred.reviewNotes!.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.s3),
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.s3),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceSunken,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Verifier Notes:',
                                      style: AppTypography.caption.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      cred.reviewNotes!,
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
              ],
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.s8),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (err, _) => Center(
            child: Column(
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: AppColors.error,
                ),
                const SizedBox(height: AppSpacing.s4),
                Text('Failed to load credentials', style: AppTypography.h4),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  'اسناد لوڈ نہیں ہو سکیں۔',
                  style: AppTypography.urduLabel.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: AppSpacing.s4),
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(teacherProfileProvider),
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
