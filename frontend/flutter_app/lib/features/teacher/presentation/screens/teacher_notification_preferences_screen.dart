import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../widgets/teacher_subpage_header.dart';

class TeacherNotificationPreferencesScreen extends ConsumerStatefulWidget {
  const TeacherNotificationPreferencesScreen({super.key});

  @override
  ConsumerState<TeacherNotificationPreferencesScreen> createState() =>
      _TeacherNotificationPreferencesScreenState();
}

class _TeacherNotificationPreferencesScreenState
    extends ConsumerState<TeacherNotificationPreferencesScreen> {
  bool _appStatusUpdates = true;
  bool _matchAlerts = true;
  bool _credentialUpdates = true;
  bool _hiringOffers = true;

  bool _platformAnnouncements = true;
  bool _featureUpdates = false;

  bool _pushEnabled = true;
  bool _emailEnabled = true;

  String _saveStateText = 'Saved ✓';

  void _triggerSaving() {}

  @override
  Widget build(BuildContext context) {
    return TeacherSubpageScaffold(
      header: TeacherSubpageHeader(
        fallbackRoute: Routes.teacherNotifications,
        titleEn: 'Notification Preferences',
        titleUr: 'اطلاعات کی ترجیحات',
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.successSubtle,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Text(
            _saveStateText,
            style: AppTypography.caption.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(
          MediaQuery.sizeOf(context).width < 360
              ? AppSpacing.s4
              : AppSpacing.s5,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose which alerts you receive as a Registered Educator. Critical account security and credential status notices always remain enabled.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.s6),

            _buildSectionHeader(
              'Educator Activity Alerts',
              'تدریسی سرگرمی کے اعلانات',
            ),
            const SizedBox(height: AppSpacing.s3),
            AppCard(
              child: Column(
                children: [
                  _buildSettingRow(
                    title: 'Direct Hiring Offers',
                    titleUr: 'تدریسی پیشکشیں',
                    desc:
                        'Instant alerts when a Madrasa sends an official hiring offer.',
                    value: _hiringOffers,
                    onChanged: (val) {
                      setState(() => _hiringOffers = val);
                      _triggerSaving();
                    },
                  ),
                  const Divider(),
                  _buildSettingRow(
                    title: 'Job Application Status Changes',
                    titleUr: 'درخواست کی تازہ ترین صورتحال',
                    desc:
                        'When an institution shortlists or reviews your application.',
                    value: _appStatusUpdates,
                    onChanged: (val) {
                      setState(() => _appStatusUpdates = val);
                      _triggerSaving();
                    },
                  ),
                  const Divider(),
                  _buildSettingRow(
                    title: 'Smart Job Match Alerts',
                    titleUr: 'نئی ملازمتوں کی معلومات',
                    desc:
                        'Alerts when open vacancies match your subjects & location.',
                    value: _matchAlerts,
                    onChanged: (val) {
                      setState(() => _matchAlerts = val);
                      _triggerSaving();
                    },
                  ),
                  const Divider(),
                  _buildSettingRow(
                    title: 'Credential Verification Decisions',
                    titleUr: 'اسناد کی تصدیقی صورتحال',
                    desc:
                        'When platform verifiers review your submitted degree documents.',
                    value: _credentialUpdates,
                    onChanged: (val) {
                      setState(() => _credentialUpdates = val);
                      _triggerSaving();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s6),

            _buildSectionHeader('Announcements', 'اعلانات و خبریں'),
            const SizedBox(height: AppSpacing.s3),
            AppCard(
              child: Column(
                children: [
                  _buildSettingRow(
                    title: 'Platform Announcements',
                    titleUr: 'پلیٹ فارم کے اعلانات',
                    desc:
                        'Important notices about platform policy, scheduled maintenance, or data updates.',
                    value: _platformAnnouncements,
                    onChanged: (val) {
                      setState(() => _platformAnnouncements = val);
                      _triggerSaving();
                    },
                  ),
                  const Divider(),
                  _buildSettingRow(
                    title: 'Feature & Update Alerts',
                    titleUr: 'نئی سہولتیں و ترقیات',
                    desc:
                        'Occasional emails when significant new features are available.',
                    value: _featureUpdates,
                    onChanged: (val) {
                      setState(() => _featureUpdates = val);
                      _triggerSaving();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s6),

            _buildSectionHeader('Delivery Channels', 'مواصلاتی ذرائع'),
            const SizedBox(height: AppSpacing.s3),
            AppCard(
              child: Column(
                children: [
                  _buildSettingRow(
                    title: 'Push Notifications (FCM)',
                    titleUr: 'موبائل اطلاعات',
                    desc:
                        'Receive real-time push alerts on your mobile device.',
                    value: _pushEnabled,
                    onChanged: (val) {
                      setState(() => _pushEnabled = val);
                      _triggerSaving();
                    },
                  ),
                  const Divider(),
                  _buildSettingRow(
                    title: 'Email Notifications',
                    titleUr: 'ای میل اطلاعات',
                    desc: 'Receive digest and instant notification emails.',
                    value: _emailEnabled,
                    onChanged: (val) {
                      setState(() => _emailEnabled = val);
                      _triggerSaving();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String titleUr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.h4),
        Text(
          titleUr,
          style: AppTypography.caption.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingRow({
    required String title,
    required String titleUr,
    required String desc,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                titleUr,
                style: AppTypography.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          );
          final toggle = MergeSemantics(
            child: Semantics(
              label: '$title. $titleUr. $desc',
              toggled: value,
              child: Switch.adaptive(
                value: value,
                onChanged: onChanged,
                thumbColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? Colors.white
                      : AppColors.textTertiary,
                ),
                activeTrackColor: AppColors.primary,
                inactiveThumbColor: AppColors.textTertiary,
                inactiveTrackColor: AppColors.surfaceSunken,
                trackOutlineColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? AppColors.primary
                      : AppColors.borderStrong,
                ),
              ),
            ),
          );
          if (constraints.maxWidth < 260) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                copy,
                Align(alignment: Alignment.centerRight, child: toggle),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: copy),
              toggle,
            ],
          );
        },
      ),
    );
  }
}
