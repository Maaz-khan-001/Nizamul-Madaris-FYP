import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_app/core/utils/date_formatter.dart';
import 'package:flutter_app/localization/app_strings.dart';
import 'package:flutter_app/features/auth/data/models/auth_dto.dart';
import 'package:flutter_app/features/tenant/data/models/module2_dto.dart'
    show PagedList;
import 'package:flutter_app/shared/widgets/ui/ui.dart';
import 'package:flutter_app/theme/app_theme_tokens.dart';
import 'package:flutter_app/shared/widgets/navigation/app_subpage_header.dart';
import 'package:flutter_app/features/settings/presentation/reauth_flow.dart';
import '../../data/models/notification_event_dto.dart';
import '../notification_event_feedback.dart';
import '../providers/notification_event_providers.dart';

class NotificationCenterScreen extends ConsumerStatefulWidget {
  const NotificationCenterScreen({
    super.key,
    required this.fallbackRoute,
    required this.preferencesRoute,
  });

  final String fallbackRoute;
  final String preferencesRoute;

  @override
  ConsumerState<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

const int _pageSize = 20;

class _NotificationCenterScreenState
    extends ConsumerState<NotificationCenterScreen> {
  bool _unreadOnly = false;
  String? _type;
  bool _markingAllRead = false;

  Object? _basePage;
  final List<AppNotificationDto> _more = [];

  bool _loadingMore = false;
  bool _moreFailed = false;
  bool _ended = false;

  void _resetMore(Object? base) {}

  Future<void> _loadMore(PagedList<AppNotificationDto> first) async {}

  NotificationFilter get _filter =>
      NotificationFilter(unreadOnly: _unreadOnly, type: _type);

  Future<void> _markAllRead() async {}

  Future<void> _open(AppNotificationDto item) async {}

  @override
  Widget build(BuildContext context) {
    final result = ref.watch(notificationListProvider(_filter));
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _NotificationHeader(
            title: AppBilingualStrings.notifications.en,
            titleUr: AppBilingualStrings.notifications.ur,
            fallbackRoute: widget.fallbackRoute,
          ),
          Expanded(
            child: HideOnScrollHeader(
              header: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    AppOutlineButton(
                      isSmall: true,
                      label: 'Mark all read',
                      icon: _markingAllRead
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.done_all_rounded, size: 18),
                      onPressed: _markingAllRead ? null : _markAllRead,
                    ),
                    const SizedBox(width: 8),
                    AppOutlineButton(
                      isSmall: true,
                      label: 'Refresh',
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      onPressed: () {
                        ref.invalidate(notificationListProvider);
                        ref.invalidate(notificationUnreadCountProvider);
                      },
                    ),
                    const SizedBox(width: 8),
                    AppOutlineButton(
                      isSmall: true,
                      label: 'Preferences',
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      onPressed: () => context.push(widget.preferencesRoute),
                    ),

                    const SizedBox(width: 16),
                    Container(
                      width: 1,
                      height: 24,
                      color: AppColors.borderDefault,
                    ),
                    const SizedBox(width: 16),

                    FilterChip(
                      label: const Text('Unread'),
                      selected: _unreadOnly,
                      onSelected: (value) => setState(() {
                        _unreadOnly = value;
                        _resetMore(null);
                      }),
                    ),
                    const SizedBox(width: 8),
                    for (final entry in const {
                      null: 'All',
                      'results_uploaded': 'Results',
                      'fee_updates': 'Fees',
                      'events_announcements': 'Events',
                      'platform_announcements': 'Platform',
                    }.entries) ...[
                      ChoiceChip(
                        label: Text(entry.value),
                        selected: _type == entry.key,
                        onSelected: (_) => setState(() {
                          _type = entry.key;
                          _resetMore(null);
                        }),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              child: result.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) {
                  final feedback = NotificationEventFeedback.load(
                    error,
                    resourceEn: 'notifications',
                    resourceUr: 'اطلاعات',
                  );
                  return AppErrorState(
                    title: feedback.title,
                    subtitle: feedback.subtitle,
                    onRetry: () =>
                        ref.invalidate(notificationListProvider(_filter)),
                  );
                },
                data: (page) {
                  if (!identical(page, _basePage)) _resetMore(page);
                  final items = [...page.items, ..._more];
                  if (items.isEmpty) {
                    return SingleChildScrollView(
                      child: AppEmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: _unreadOnly || _type != null
                            ? 'No matching notifications / کوئی متعلقہ اطلاع نہیں'
                            : 'No notifications / کوئی اطلاع نہیں',
                        subtitle: _unreadOnly || _type != null
                            ? 'Try changing the selected filters. / منتخب فلٹر تبدیل کرکے دیکھیں۔'
                            : 'New account activity will appear here. / اکاؤنٹ کی نئی سرگرمی یہاں نظر آئے گی۔',
                      ),
                    );
                  }
                  final more =
                      !_ended &&
                      !_moreFailed &&
                      page.items.length >= _pageSize &&
                      (page.meta?.total ?? items.length + 1) > items.length;
                  return RefreshIndicator(
                    onRefresh: () async =>
                        ref.invalidate(notificationListProvider(_filter)),
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      itemCount: items.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, index) {
                        if (index == items.length) {
                          if (_loadingMore || more) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            );
                          }
                          if (_moreFailed) {
                            return Center(
                              child: AppTextButton(
                                label: 'Could not load more. Retry',
                                onPressed: () {
                                  setState(() => _moreFailed = false);
                                  _loadMore(page);
                                },
                              ),
                            );
                          }
                          return const SizedBox(height: 8);
                        }
                        final item = items[index];
                        return _NotificationTile(
                          item: item,
                          onTap: () => _open(item),
                        );
                      },
                    ),
                  );
                },
              ),
              onNearEnd: () {
                final first = result.asData?.value;
                if (first != null &&
                    first.items.length >= _pageSize &&
                    !_moreFailed) {
                  _loadMore(first);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});
  final AppNotificationDto item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = item.isCritical ? AppColors.error : AppColors.primary;
    return Material(
      color: item.isRead
          ? AppColors.surfaceDefault
          : color.withValues(alpha: .07),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(
              color: item.isCritical ? color : AppColors.borderDefault,
            ),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: .12),
                foregroundColor: color,
                child: Icon(
                  item.isCritical ? Icons.warning_amber : Icons.notifications,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: item.isRead
                                  ? FontWeight.w400
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        if (!item.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      style: AppTypography.bodySmall,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppDateFormatter.formatDateTime(item.createdAt),
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textSecondary.withValues(alpha: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationPreferencesScreen extends ConsumerWidget {
  const NotificationPreferencesScreen({super.key, required this.fallbackRoute});
  final String fallbackRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(notificationPreferencesProvider);
    return Scaffold(
      body: Column(
        children: [
          _NotificationHeader(
            title: AppBilingualStrings.notificationPreferences.en,
            titleUr: AppBilingualStrings.notificationPreferences.ur,
            fallbackRoute: fallbackRoute,
          ),
          Expanded(
            child: prefs.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) {
                final feedback = NotificationEventFeedback.load(
                  error,
                  resourceEn: 'notification preferences',
                  resourceUr: 'اطلاعات کی ترجیحات',
                );
                return AppErrorState(
                  title: feedback.title,
                  subtitle: feedback.subtitle,
                  onRetry: () =>
                      ref.invalidate(notificationPreferencesProvider),
                );
              },
              data: (value) => _NotificationPreferencesEditor(
                initialValue: value,
                fallbackRoute: fallbackRoute,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationPreferencesEditor extends ConsumerStatefulWidget {
  const _NotificationPreferencesEditor({
    required this.initialValue,
    required this.fallbackRoute,
  });

  final NotificationPreferencesDto initialValue;
  final String fallbackRoute;

  @override
  ConsumerState<_NotificationPreferencesEditor> createState() =>
      _NotificationPreferencesEditorState();
}

class _NotificationPreferencesEditorState
    extends ConsumerState<_NotificationPreferencesEditor> {
  late NotificationPreferencesDto _value;
  final Set<String> _savingKeys = {};

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant _NotificationPreferencesEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue && _savingKeys.isEmpty) {
      _value = widget.initialValue;
    }
  }

  Future<void> _save(
    Map<String, dynamic> values, {
    bool? master,
    required String savingKey,
  }) async {}

  Widget _preferenceToggle({
    required String keyName,
    required String title,
    String? urdu,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    final saving = _savingKeys.contains(keyName);
    return InkWell(
      key: Key('pref-$keyName'),
      onTap: onChanged == null ? null : () => onChanged(!value),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    style: AppTypography.body.copyWith(
                      color: onChanged == null
                          ? AppColors.textTertiary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (urdu != null)
                    Text(
                      urdu,
                      style: AppTypography.urduLabel.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            if (saving)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Switch.adaptive(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }

  Widget _group({
    required IconData icon,
    required String title,
    required String urdu,
    required List<Widget> children,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, size: 20, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(child: Text(title, style: AppTypography.h6)),
            ],
          ),
          Text(
            urdu,
            style: AppTypography.urduLabel.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
          const Divider(height: AppSpacing.s6),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quiet = _value.prefsJson['quiet_hours_enabled'] == true;
    final start = _value.prefsJson['quiet_hours_start'] as int? ?? 22;
    final end = _value.prefsJson['quiet_hours_end'] as int? ?? 7;
    final masterEnabled = _value.masterEnabled;
    final stackHourPickers =
        MediaQuery.sizeOf(context).width < 480 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final labels = _preferenceLabelsFor(widget.fallbackRoute);
    final topics = {...labels}..remove('sound_non_critical');
    final sound = labels['sound_non_critical']!;
    final width = MediaQuery.sizeOf(context).width;
    final pad = width >= 600 ? AppSpacing.s6 : AppSpacing.s4;

    Widget hour(String label, String key, int value) => _HourPicker(
      label: label,
      value: value,
      onChanged: _savingKeys.contains(key)
          ? null
          : (h) => _save({key: h}, savingKey: key),
    );

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: EdgeInsets.fromLTRB(pad, AppSpacing.s4, pad, AppSpacing.s8),
          children: [
            _group(
              icon: Icons.notifications_active_outlined,
              title: 'General',
              urdu: 'تمام اطلاعات ایک ساتھ بند یا چالو کریں۔',
              children: [
                _preferenceToggle(
                  keyName: 'master',
                  title: 'All notifications',
                  urdu:
                      'بند کرنے پر بھی اہم سیکیورٹی اور اکاؤنٹ کی اطلاعات آتی رہیں گی۔',
                  value: masterEnabled,
                  onChanged: _savingKeys.contains('master')
                      ? null
                      : (enabled) => _save(
                          const {},
                          master: enabled,
                          savingKey: 'master',
                        ),
                ),
                _preferenceToggle(
                  keyName: 'sound_non_critical',
                  title: sound.$1,
                  urdu: sound.$2,
                  value:
                      masterEnabled &&
                      (_value.prefsJson['sound_non_critical'] as bool? ?? true),
                  onChanged:
                      masterEnabled &&
                          !_savingKeys.contains('sound_non_critical')
                      ? (enabled) => _save({
                          'sound_non_critical': enabled,
                        }, savingKey: 'sound_non_critical')
                      : null,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            _group(
              icon: Icons.tune_rounded,
              title: 'What to notify me about',
              urdu: 'جن موضوعات کی اطلاع آپ چاہتے ہیں انہیں چالو رکھیں۔',
              children: [
                for (final entry in topics.entries)
                  _preferenceToggle(
                    keyName: entry.key,
                    title: entry.value.$1,
                    urdu: entry.value.$2,
                    value:
                        masterEnabled &&
                        (_value.prefsJson[entry.key] as bool? ?? true),
                    onChanged: masterEnabled && !_savingKeys.contains(entry.key)
                        ? (enabled) =>
                              _save({entry.key: enabled}, savingKey: entry.key)
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            _group(
              icon: Icons.bedtime_outlined,
              title: 'Quiet hours',
              urdu: 'اس وقت میں غیر اہم اطلاعات خاموش رہیں گی۔',
              children: [
                _preferenceToggle(
                  keyName: 'quiet_hours_enabled',
                  title: masterEnabled
                      ? 'Mute $start:00 to $end:00'
                      : 'Quiet hours',
                  urdu: masterEnabled
                      ? null
                      : 'یہ ترتیب دینے کے لیے پہلے تمام اطلاعات چالو کریں۔',
                  value: masterEnabled && quiet,
                  onChanged:
                      masterEnabled &&
                          !_savingKeys.contains('quiet_hours_enabled')
                      ? (enabled) => _save({
                          'quiet_hours_enabled': enabled,
                        }, savingKey: 'quiet_hours_enabled')
                      : null,
                ),
                if (masterEnabled && quiet) ...[
                  const SizedBox(height: AppSpacing.s3),
                  if (stackHourPickers) ...[
                    hour('Starts', 'quiet_hours_start', start),
                    const SizedBox(height: AppSpacing.s3),
                    hour('Ends', 'quiet_hours_end', end),
                  ] else
                    Row(
                      children: [
                        Expanded(
                          child: hour('Starts', 'quiet_hours_start', start),
                        ),
                        const SizedBox(width: AppSpacing.s3),
                        Expanded(child: hour('Ends', 'quiet_hours_end', end)),
                      ],
                    ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            Container(
              padding: const EdgeInsets.all(AppSpacing.s4),
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: Text(
                      'سیکیورٹی، اکاؤنٹ اور ادائیگی سے متعلق اہم اطلاعات ہمیشہ آتی ہیں اور بند نہیں کی جا سکتیں۔',
                      style: AppTypography.urduBody.copyWith(
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Map<String, (String, String)> _preferenceLabelsFor(String fallbackRoute) {
  return {};
}

class _NotificationHeader extends StatelessWidget {
  const _NotificationHeader({
    required this.title,
    required this.titleUr,
    required this.fallbackRoute,
  });
  final String title;
  final String titleUr;
  final String fallbackRoute;

  @override
  Widget build(BuildContext context) => AppSubpageHeader(
    fallbackRoute: fallbackRoute,
    titleEn: title,
    titleUr: titleUr,
  );
}

class _HourPicker extends StatelessWidget {
  const _HourPicker({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final int value;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<int>(
    initialValue: value,
    dropdownColor: AppColors.surfaceDefault,
    style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
    icon: const Icon(
      Icons.keyboard_arrow_down_rounded,
      color: AppColors.textSecondary,
    ),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: AppTypography.bodySmall.copyWith(
        color: AppColors.textSecondary,
      ),
    ),
    items: List.generate(
      24,
      (hour) => DropdownMenuItem(
        value: hour,
        child: Text(
          '${hour.toString().padLeft(2, '0')}:00',
          style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
        ),
      ),
    ),
    onChanged: onChanged == null
        ? null
        : (hour) {
            if (hour != null) onChanged!(hour);
          },
  );
}
