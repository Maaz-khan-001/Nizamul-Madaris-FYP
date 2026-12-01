import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../widgets/teacher_subpage_header.dart';

class TeacherNotificationsScreen extends ConsumerStatefulWidget {
  const TeacherNotificationsScreen({super.key});

  @override
  ConsumerState<TeacherNotificationsScreen> createState() =>
      _TeacherNotificationsScreenState();
}

class _TeacherNotificationsScreenState
    extends ConsumerState<TeacherNotificationsScreen> {
  String _selectedChip = 'All';
  bool _allMarkedRead = false;

  final List<Map<String, dynamic>> _todayNotifications = [
    {
      'id': 'n1',
      'title': 'Hiring offer received from Jamia Islamia',
      'body':
          'Jamia Islamia Lahore sent you an official hiring offer for Hadith Lecturer.',
      'urdu': 'جامعہ اسلامیہ لاہور کی جانب سے تدریسی پیشکش موصول ہوئی',
      'icon': Icons.stars_rounded,
      'iconColor': AppColors.success,
      'iconBg': AppColors.successSubtle,
      'badgeText': 'Hiring Offer',
      'badgeType': 'success',
      'category': 'Job Application',
      'time': '15 min ago',
      'isUnread': true,
      'isCritical': true,
    },
    {
      'id': 'n2',
      'title': 'Degree credential approved',
      'body':
          'Your Shahadat-ul-Alamiyah credential version was verified and approved by platform verifiers.',
      'urdu': 'آپ کی سند / ڈگری تصدیق کے بعد منظور کر لی گئی ہے',
      'icon': Icons.school_outlined,
      'iconColor': AppColors.primary,
      'iconBg': AppColors.primarySubtle,
      'badgeText': 'Credential Approved',
      'badgeType': 'primary',
      'category': 'Credentials',
      'time': '1 hr ago',
      'isUnread': true,
      'isCritical': false,
    },
    {
      'id': 'n3',
      'title': '3 new matching job postings',
      'body':
          'New positions matching your Fiqh & Arabic subjects were posted in Lahore.',
      'urdu': 'آپ کے مضمون کے مطابق 3 نئی ملازمتیں دستیاب ہیں',
      'icon': Icons.auto_awesome,
      'iconColor': AppColors.info,
      'iconBg': AppColors.infoSubtle,
      'badgeText': 'Match Alert',
      'badgeType': 'info',
      'category': 'Smart Match',
      'time': '3 hr ago',
      'isUnread': true,
      'isCritical': false,
    },
  ];

  final List<Map<String, dynamic>> _earlierNotifications = [
    {
      'id': 'n4',
      'title': 'Application viewed by Madrasa Al-Ilm',
      'body':
          'Your application for Quran & Tajweed Lecturer was reviewed by tenant admin.',
      'urdu': 'مدرسۃ العلم نے آپ کی درخواست کا جائزہ لیا ہے',
      'icon': Icons.remove_red_eye_outlined,
      'iconColor': AppColors.info,
      'iconBg': AppColors.infoSubtle,
      'badgeText': 'Viewed',
      'badgeType': 'info',
      'category': 'Application',
      'time': 'Yesterday',
      'isUnread': false,
      'isCritical': false,
    },
    {
      'id': 'n5',
      'title': 'Teacher profile verification approved',
      'body': 'Your educator registration account is active and verified.',
      'urdu': 'آپ کا ٹیچر پروفائل پلیٹ فارم پر منظور کر لیا گیا ہے',
      'icon': Icons.check_circle_outline,
      'iconColor': AppColors.success,
      'iconBg': AppColors.successSubtle,
      'badgeText': 'Account Active',
      'badgeType': 'success',
      'category': 'Account',
      'time': '3 days ago',
      'isUnread': false,
      'isCritical': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final allNotifs = [..._todayNotifications, ..._earlierNotifications];
    final unreadCount = _allMarkedRead
        ? 0
        : allNotifs.where((n) => n['isUnread'] == true).length;

    return TeacherSubpageScaffold(
      header: TeacherSubpageHeader(
        fallbackRoute: Routes.teacherDashboard,
        titleEn: 'Notifications',
        titleUr: 'اطلاعات و اعلانات',
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (unreadCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '$unreadCount',
                  style: AppTypography.caption.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(width: AppSpacing.s2),
            AppOutlineButton(
              isSmall: true,
              label: 'Preferences',
              icon: const Icon(Icons.tune_rounded, size: 18),
              onPressed: () =>
                  context.go(Routes.teacherNotificationPreferences),
            ),
            const SizedBox(width: AppSpacing.s2),
            AppOutlineButton(
              isSmall: true,
              label: 'Read all',
              icon: const Icon(Icons.done_all_rounded, size: 18),
              onPressed: () {
                setState(() => _allMarkedRead = true);
                AppToast.show(
                  context,
                  'تمام اطلاعات پڑھ لی گئیں۔',
                  type: ToastType.success,
                );
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children:
                    [
                      'All',
                      'Unread',
                      'Applications',
                      'Credentials',
                      'Match Alerts',
                    ].map((chip) {
                      final isSelected = _selectedChip == chip;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.s2),
                        child: ChoiceChip(
                          label: Text(chip),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) setState(() => _selectedChip = chip);
                          },
                          labelStyle: TextStyle(
                            color: isSelected
                                ? AppColors.textInverse
                                : AppColors.textSecondary,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      );
                    }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.s6),

            Text(
              'Today',
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.s2),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _todayNotifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s3),
              itemBuilder: (ctx, idx) {
                final n = _todayNotifications[idx];
                final isUnread = !_allMarkedRead && (n['isUnread'] as bool);

                return _buildNotifCard(n, isUnread);
              },
            ),
            const SizedBox(height: AppSpacing.s6),

            Text(
              'Earlier',
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.s2),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _earlierNotifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s3),
              itemBuilder: (ctx, idx) {
                final n = _earlierNotifications[idx];
                return _buildNotifCard(n, false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotifCard(Map<String, dynamic> n, bool isUnread) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: isUnread ? AppColors.surfaceCanvas : AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: isUnread
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.borderDefault,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.s2),
            decoration: BoxDecoration(
              color: n['iconBg'] as Color,
              shape: BoxShape.circle,
            ),
            child: Icon(
              n['icon'] as IconData,
              color: n['iconColor'] as Color,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        n['title'] as String,
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: isUnread
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    Text(
                      n['time'] as String,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  n['urdu'] as String,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  n['body'] as String,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
