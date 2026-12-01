import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/admin_moderation_dto.dart';
import '../admin_feedback.dart';
import '../providers/admin_notifier.dart';
import '../widgets/admin_access.dart';
import '../widgets/admin_registration_widgets.dart';

class CredentialQueueScreen extends ConsumerStatefulWidget {
  const CredentialQueueScreen({super.key});

  @override
  ConsumerState<CredentialQueueScreen> createState() =>
      _CredentialQueueScreenState();
}

class _CredentialQueueScreenState extends ConsumerState<CredentialQueueScreen> {
  final _searchController = TextEditingController();
  String _status = 'pending';
  String _submissionType = 'all';

  static const _statuses = <String>[
    'all',
    'pending',
    'under_review',
    'approved',
    'rejected',
    'expired',
    'superseded',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final access = AdminAccess(ref.watch(rbacProvider));
    if (!access.canViewCredentialQueue) {
      return const AppEmptyState(
        title: 'Credential queue unavailable',
        subtitle: 'Your platform role does not include this queue.',
        icon: Icons.lock_outline,
      );
    }

    final credentials = ref.watch(adminCredentialListProvider);
    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      body: credentials.when(
        loading: () => const _CredentialSkeleton(),
        error: (error, _) => AppErrorState(
          title: AdminFeedback.load(
            error,
            resourceEn: 'credentials',
            resourceUr: 'اسناد',
          ).title,
          subtitle: AdminFeedback.load(
            error,
            resourceEn: 'credentials',
            resourceUr: 'اسناد',
          ).subtitle,
          onRetry: () => ref.invalidate(adminCredentialListProvider),
        ),
        data: (items) {
          final visible = _filter(items);
          return ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            children: [
              AdminPageHeader(
                title: 'Credential Verification Queue',
                urduTitle: 'اسناد کی تصدیق قطار',
                breadcrumb: 'Dashboard > Moderation > Credential Verification',
                trailing: AppOutlineButton(
                  label: 'Refresh',
                  isSmall: true,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  onPressed: () => ref.invalidate(adminCredentialListProvider),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s6,
                  0,
                  AppSpacing.s6,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AdminCollapsibleFilterPanel(
                      title: 'Credential Filters & Search',
                      urduTitle: 'اسناد کے فلٹرز اور تلاش',
                      summary:
                          'Filtered by: $_status · ${_submissionType != 'all' ? _submissionType : 'All submissions'}',
                      activeCount:
                          (_submissionType != 'all' ? 1 : 0) +
                          (_status != 'pending' ? 1 : 0) +
                          (_searchController.text.trim().isNotEmpty ? 1 : 0),
                      onReset: () => setState(() {
                        _searchController.clear();
                        _status = 'pending';
                        _submissionType = 'all';
                      }),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText: 'Search by teacher name or subject',
                              prefixIcon: Icon(Icons.search_rounded),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          const AdminSectionLabel('Submission type'),
                          const SizedBox(height: AppSpacing.s2),
                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: [
                              _choice('all', 'All', _submissionType, (value) {
                                setState(() => _submissionType = value);
                              }),
                              _choice(
                                'initial',
                                'Initial Submission',
                                _submissionType,
                                (value) {
                                  setState(() => _submissionType = value);
                                },
                              ),
                              _choice(
                                'update',
                                'Update Submission',
                                _submissionType,
                                (value) {
                                  setState(() => _submissionType = value);
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          const AdminSectionLabel('Status'),
                          const SizedBox(height: AppSpacing.s2),
                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: _statuses
                                .map(
                                  (status) => _choice(
                                    status,
                                    _label(status),
                                    _status,
                                    (value) => setState(() => _status = value),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Align(
                            alignment: Alignment.centerRight,
                            child: AppTextButton(
                              label: 'Clear All',
                              onPressed: () => setState(() {
                                _searchController.clear();
                                _status = 'pending';
                                _submissionType = 'all';
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      '${visible.length} credentials · '
                      '${visible.where((item) => !item.isUpdate).length} initial · '
                      '${visible.where((item) => item.isUpdate).length} updates',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 760) {
                          if (visible.isEmpty) {
                            return const AppEmptyState(
                              title: 'No Pending Credentials',
                              subtitle:
                                  'No credential submissions match these filters.',
                              icon: Icons.verified_user_outlined,
                            );
                          }
                          return Column(
                            children: visible
                                .map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.s3,
                                    ),
                                    child: _CredentialCard(
                                      item: item,
                                      onOpen: () => context.go(
                                        Routes.adminCredentialDetail(item.id),
                                        extra: item,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          );
                        }
                        return AppDesktopTable<AdminCredentialDto>(
                          rows: visible,
                          emptyMessage:
                              'No Pending Credentials / کوئی زیرِ التواء اسناد نہیں',
                          onRowTap: (item) => context.go(
                            Routes.adminCredentialDetail(item.id),
                            extra: item,
                          ),
                          columns: [
                            AppTableColumn(
                              header: 'TEACHER NAME',
                              flex: 3,
                              builder: (item) =>
                                  _tableText(item.teacherName, bold: true),
                            ),
                            AppTableColumn(
                              header: 'SUBMISSION TYPE',
                              flex: 2,
                              builder: (item) =>
                                  _tableText(item.submissionType),
                            ),
                            AppTableColumn(
                              header: 'CREDENTIAL',
                              flex: 3,
                              builder: (item) => _tableText(item.title),
                            ),
                            AppTableColumn(
                              header: 'STATUS',
                              flex: 2,
                              builder: (item) =>
                                  CredentialStatusBadge(status: item.status),
                            ),
                            AppTableColumn(
                              header: 'SUBMISSION DATE',
                              flex: 2,
                              builder: (item) =>
                                  _tableText(item.submittedDateLabel),
                            ),
                            AppTableColumn(
                              header: 'ACTIONS',
                              flex: 2,
                              builder: (item) => AppTextButton(
                                label: 'Open Detail',
                                onPressed: () => context.go(
                                  Routes.adminCredentialDetail(item.id),
                                  extra: item,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<AdminCredentialDto> _filter(List<AdminCredentialDto> items) {
    return [];
  }

  Widget _choice(
    String value,
    String label,
    String selected,
    ValueChanged<String> onSelected,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: value == selected,
      onSelected: (_) => onSelected(value),
    );
  }

  String _label(String value) => value
      .split('_')
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');

  Widget _tableText(String value, {bool bold = false}) => Text(
    value.isEmpty ? '—' : value,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTypography.bodySmall.copyWith(
      fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
    ),
  );
}

class CredentialStatusBadge extends StatelessWidget {
  const CredentialStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final type = switch (status) {
      'approved' => BadgeType.success,
      'rejected' => BadgeType.error,
      'under_review' => BadgeType.warning,
      'expired' || 'superseded' => BadgeType.inactive,
      _ => BadgeType.info,
    };
    final label = status
        .split('_')
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
    return AppStatusBadge(label: label, type: type);
  }
}

class _CredentialCard extends StatelessWidget {
  const _CredentialCard({required this.item, required this.onOpen});

  final AdminCredentialDto item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(item.teacherName, style: AppTypography.h5)),
              CredentialStatusBadge(status: item.status),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(item.title, style: AppTypography.body),
          const SizedBox(height: AppSpacing.s2),
          Text(
            '${item.submissionType} · Version ${item.versionNumber} · ${item.submittedDateLabel}',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Align(
            alignment: Alignment.centerRight,
            child: AppTextButton(label: 'Open Detail', onPressed: onOpen),
          ),
        ],
      ),
    );
  }
}

class _CredentialSkeleton extends StatelessWidget {
  const _CredentialSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s6),
      children: const [
        AppSkeleton(width: double.infinity, height: 170),
        SizedBox(height: AppSpacing.s4),
        AppSkeleton(width: double.infinity, height: 320),
      ],
    );
  }
}
