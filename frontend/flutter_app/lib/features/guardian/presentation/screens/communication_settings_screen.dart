import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_layout.dart';
import '../../data/models/guardian_comm_dto.dart';
import '../providers/guardian_comm_notifier.dart';
import '../guardian_communication_feedback.dart';

class CommunicationSettingsScreen extends ConsumerStatefulWidget {
  const CommunicationSettingsScreen({super.key});

  @override
  ConsumerState<CommunicationSettingsScreen> createState() =>
      _CommunicationSettingsScreenState();
}

class _CommunicationSettingsScreenState
    extends ConsumerState<CommunicationSettingsScreen> {
  bool _initialized = false;
  bool _isSaving = false;

  late bool _monthlySummaryEnabled;
  late bool _channelSms;
  late bool _channelEmail;
  late String _summaryLanguage;
  late int _absenceAlertThreshold;

  void _syncFromDto(CommSettingsDto dto) {}

  bool _hasUnsavedChanges(CommSettingsDto original) {
    return false;
  }

  Future<void> _handleSave() async {}

  void _handleDiscard(CommSettingsDto original) {}

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(commSettingsProvider);
    final rbac = ref.watch(rbacProvider);
    final isOwnerAdmin = rbac.isOwnerAdmin;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSubpageHeader(
          fallbackRoute: Routes.tenantDashboard,
          titleEn: 'Communication Settings',
          titleUr: 'رابطے کی ترتیبات',
        ),
        Expanded(
          child: TenantScreenScope(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(commSettingsProvider.notifier).refresh(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s4,
                  AppSpacing.s4,
                  AppSpacing.s4,
                  AppSpacing.s8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!isOwnerAdmin) ...[
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.s4),
                        decoration: BoxDecoration(
                          color: AppColors.warningSubtle,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.lock, color: AppColors.warning),
                            SizedBox(width: AppSpacing.s3),
                            Expanded(
                              child: Text(
                                'Only the Owner_Admin can modify institution communication parameters. Displaying in read-only mode.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                    ],

                    settingsAsync.when(
                      loading: () => const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.s8),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                      error: (err, _) => Container(
                        padding: const EdgeInsets.all(AppSpacing.s5),
                        decoration: BoxDecoration(
                          color: AppColors.errorSubtle,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: AppSpacing.s3),
                            Expanded(
                              child: Text(
                                GuardianCommunicationFeedback.load(err),
                                style: const TextStyle(color: AppColors.error),
                              ),
                            ),
                            TextButton(
                              onPressed: () => ref
                                  .read(commSettingsProvider.notifier)
                                  .refresh(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                      data: (settings) {
                        if (!_initialized) {
                          _syncFromDto(settings);
                        }
                        final hasChanges = _hasUnsavedChanges(settings);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildMonthlySummaryCard(isOwnerAdmin),
                            const SizedBox(height: AppSpacing.s4),

                            _buildAutomatedAlertsCard(isOwnerAdmin),
                            const SizedBox(height: AppSpacing.s4),

                            _buildSmsProviderCard(settings),
                            const SizedBox(height: AppSpacing.s6),

                            if (isOwnerAdmin)
                              _buildSaveBar(
                                hasChanges,
                                () => _handleDiscard(settings),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthlySummaryCard(bool canEdit) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s5),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s2),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.calendar_month,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Summary Dispatch',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'ماہانہ تعلیمی و حاضری خلاصہ کی ترسیل',
                      textDirection: TextDirection.rtl,
                      style: AppTypography.urduLabel.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _monthlySummaryEnabled,
                activeTrackColor: AppColors.primary,
                activeThumbColor: Colors.white,
                onChanged: canEdit
                    ? (v) => setState(() => _monthlySummaryEnabled = v)
                    : null,
              ),
            ],
          ),
          const Divider(height: AppSpacing.s5),

          const Text(
            'Outbound Delivery Channels / ترسیلی ذرائع',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'ماہانہ خلاصہ اور خودکار الرٹس کے لیے ترسیلی ذریعے منتخب کریں۔',
            textDirection: TextDirection.rtl,
            style: AppTypography.urduLabel.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),

          Wrap(
            spacing: AppSpacing.s3,
            runSpacing: AppSpacing.s2,
            children: [
              FilterChip(
                label: const Text('SMS Notification'),
                selected: _channelSms,
                onSelected: canEdit
                    ? (v) => setState(() => _channelSms = v)
                    : null,
              ),
              FilterChip(
                label: const Text('Email Digest'),
                selected: _channelEmail,
                onSelected: canEdit
                    ? (v) => setState(() => _channelEmail = v)
                    : null,
              ),
              Tooltip(
                message:
                    'WhatsApp is manual only. Use Message Guardian to open the selected guardian chat.',
                child: const FilterChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.chat_outlined,
                        size: 15,
                        color: AppColors.textTertiary,
                      ),
                      SizedBox(width: 6),
                      Flexible(child: Text('WhatsApp (Manual)')),
                    ],
                  ),
                  selected: false,
                  onSelected: null,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            'واٹس ایپ پر پیغام خودکار نہیں بھیجا جاتا۔ سرپرست رابطے سے منتخب سرپرست کی چیٹ کھولی جاتی ہے۔',
            textDirection: TextDirection.rtl,
            style: AppTypography.urduLabel.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),

          const Text(
            'Summary Language / زبان کا انتخاب',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),

          _buildLanguageSelector(canEdit),
        ],
      ),
    );
  }

  Widget _buildAutomatedAlertsCard(bool canEdit) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s5),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s2),
                decoration: BoxDecoration(
                  color: AppColors.accentSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.notifications_active,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Automated Alerts Configuration',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'خودکار تنبیہات اور الرٹس کے اصول',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.s5),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Absence Alert Threshold',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'طالب علم کے $_absenceAlertThreshold دن مسلسل غیر حاضر رہنے پر سرپرست کو الرٹ بھیجا جائے گا ۔ (1 سے 10 دن)',
                    textDirection: TextDirection.rtl,
                    style: AppTypography.urduLabel.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceSunken,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.borderDefault),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 18),
                      onPressed: (canEdit && _absenceAlertThreshold > 1)
                          ? () => setState(() => _absenceAlertThreshold--)
                          : null,
                    ),
                    Flexible(
                      child: Text(
                        '$_absenceAlertThreshold days',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 18),
                      onPressed: (canEdit && _absenceAlertThreshold < 10)
                          ? () => setState(() => _absenceAlertThreshold++)
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),

          _buildInfoRow(
            icon: Icons.receipt_long,
            title: 'Fee Due Reminders',
            description:
                'فیس کی مقررہ تاریخ سے 3 دن پہلے اور فیس واجب الادا ہونے پر خودکار یاد دہانی بھیجی جاتی ہے۔',
          ),
          const SizedBox(height: AppSpacing.s3),
          _buildInfoRow(
            icon: Icons.grade,
            title: 'Examination Result Alerts',
            description:
                'امتحانی نتائج شائع ہوتے ہی سرپرست کو فوری اطلاع بھیجی جاتی ہے۔',
          ),
          const SizedBox(height: AppSpacing.s3),
          _buildInfoRow(
            icon: Icons.gavel,
            title: 'Critical & Disciplinary Alerts',
            description:
                'نظم و ضبط کی کارروائی یا معطلی پر فوری الرٹ بھیجا جاتا ہے۔ اسے بند نہیں کیا جا سکتا۔',
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelector(bool canEdit) {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        children: [
          _languageOption('ur', 'اردو', canEdit),
          _languageOption('en', 'English', canEdit),
        ],
      ),
    );
  }

  Widget _buildSmsProviderCard(CommSettingsDto settings) {
    final connected = settings.smsProviderConnected;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s5),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.restingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                connected ? Icons.sms_outlined : Icons.sms_failed_outlined,
                color: connected ? AppColors.success : AppColors.warning,
              ),
              const Text(
                'SMS Provider / ایس ایم ایس فراہم کنندہ',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              AppStatusBadge(
                label: connected ? 'CONNECTED' : 'NOT CONFIGURED',
                type: connected ? BadgeType.success : BadgeType.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            settings.smsProviderName ?? 'Not configured',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            connected
                ? 'Configured at deployment level. Accepted messages are recorded in the communication log.'
                : 'Not configured. SMS attempts will fail safely until deployment credentials are supplied.',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _languageOption(String value, String label, bool canEdit) {
    final selected = _summaryLanguage == value;
    return Expanded(
      child: Material(
        color: selected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: InkWell(
          onTap: canEdit
              ? () => setState(() => _summaryLanguage = value)
              : null,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceCanvas,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  description,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.urduLabel.copyWith(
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

  Widget _buildSaveBar(bool hasChanges, VoidCallback onDiscard) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppElevation.floatingCard,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.s3,
        runSpacing: AppSpacing.s3,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasChanges ? Icons.info_outline : Icons.check_circle_outline,
                color: hasChanges ? AppColors.warning : AppColors.success,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.s2),
              Flexible(
                child: Text(
                  hasChanges
                      ? 'You have unsaved changes'
                      : 'All settings are up to date',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: hasChanges
                        ? AppColors.warning
                        : AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (hasChanges)
                TextButton(
                  onPressed: _isSaving ? null : onDiscard,
                  child: const Text('Discard'),
                ),
              if (hasChanges) const SizedBox(width: AppSpacing.s2),
              ElevatedButton.icon(
                icon: _isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save, size: 18),
                label: const Text('Save Settings'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                    vertical: AppSpacing.s2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                onPressed: (hasChanges && !_isSaving) ? _handleSave : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
