import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_app/core/utils/location_reference.dart';
import 'package:flutter_app/providers/app_providers.dart';
import 'package:flutter_app/core/utils/date_formatter.dart';
import 'package:flutter_app/shared/widgets/ui/ui.dart';
import 'package:flutter_app/theme/app_theme_tokens.dart';
import '../../data/models/notification_event_dto.dart';
import '../notification_event_feedback.dart';
import '../providers/notification_event_providers.dart';

class AdminAnnouncementScreen extends ConsumerStatefulWidget {
  const AdminAnnouncementScreen({super.key});
  @override
  ConsumerState<AdminAnnouncementScreen> createState() =>
      _AdminAnnouncementScreenState();
}

class _AdminAnnouncementScreenState
    extends ConsumerState<AdminAnnouncementScreen> {
  String? _status;
  final Set<String> _cancellingIds = {};

  Future<void> _compose([PlatformAnnouncementDto? existing]) async {}

  Future<void> _cancel(PlatformAnnouncementDto item) async {}

  @override
  Widget build(BuildContext context) {
    final announcements = ref.watch(adminAnnouncementListProvider(_status));
    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _compose,
        icon: const Icon(Icons.campaign_outlined),
        label: const Text('Compose announcement'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Platform Announcements', style: AppTypography.h3),
                    const Text(
                      'Send or schedule messages to platform audiences.',
                    ),
                  ],
                ),
                SegmentedButton<String?>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: null, label: Text('All')),
                    ButtonSegment(value: 'scheduled', label: Text('Scheduled')),
                    ButtonSegment(value: 'sent', label: Text('Sent')),
                    ButtonSegment(value: 'cancelled', label: Text('Cancelled')),
                  ],
                  selected: {_status},
                  onSelectionChanged: (value) =>
                      setState(() => _status = value.first),
                ),
              ],
            ),
          ),
          Expanded(
            child: announcements.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) {
                final feedback = NotificationEventFeedback.load(
                  error,
                  resourceEn: 'announcements',
                  resourceUr: 'اعلانات',
                );
                return AppErrorState(
                  title: feedback.title,
                  subtitle: feedback.subtitle,
                  onRetry: () =>
                      ref.invalidate(adminAnnouncementListProvider(_status)),
                );
              },
              data: (page) => page.items.isEmpty
                  ? SingleChildScrollView(
                      child: AppEmptyState(
                        icon: Icons.campaign_outlined,
                        title: _status == null
                            ? 'No announcements / کوئی اعلان نہیں'
                            : 'No matching announcements / کوئی متعلقہ اعلان نہیں',
                        subtitle: _status == null
                            ? 'Compose a platform message to begin. / آغاز کے لیے پلیٹ فارم کا پیغام بنائیں۔'
                            : 'Change the selected status filter. / منتخب حالت کا فلٹر تبدیل کریں۔',
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 96),
                      itemCount: page.items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        final item = page.items[index];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primary.withValues(
                                alpha: .1,
                              ),
                              child: const Icon(Icons.campaign_outlined),
                            ),
                            title: Text(
                              item.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                '${item.targetAudience.replaceAll('_', ' ')} • ${item.targetCityName ?? 'City unavailable'} • ${item.status} • ${AppDateFormatter.formatDateTime(item.sendAt ?? item.sentAt ?? item.createdAt)}\n${item.body}',
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            trailing:
                                item.status == 'scheduled' &&
                                    !_cancellingIds.contains(item.id)
                                ? PopupMenuButton<String>(
                                    onSelected: (value) => value == 'edit'
                                        ? _compose(item)
                                        : _cancel(item),
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit'),
                                      ),
                                      PopupMenuItem(
                                        value: 'cancel',
                                        child: Text('Cancel schedule'),
                                      ),
                                    ],
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementDialog extends ConsumerStatefulWidget {
  const _AnnouncementDialog() : existing = null;
  final PlatformAnnouncementDto? existing;
  @override
  ConsumerState<_AnnouncementDialog> createState() =>
      _AnnouncementDialogState();
}

class _AnnouncementDialogState extends ConsumerState<_AnnouncementDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _body;
  late String _audience;
  String? _targetCityId;
  DateTime? _scheduled;
  bool _saving = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.existing?.title);
    _body = TextEditingController(text: widget.existing?.body);
    _audience = widget.existing?.targetAudience ?? 'all';
    _targetCityId = widget.existing?.targetCityId;
    _scheduled = widget.existing?.sendAt?.toLocal();
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool schedule}) async {}

  Future<void> _pickSchedule() async {}

  @override
  Widget build(BuildContext context) {
    final cityLocations = uniqueCityLocations(
      ref.watch(registrationReferenceDataProvider).asData?.value.locations ??
          const [],
    );
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? 'Compose announcement'
            : 'Edit scheduled announcement',
      ),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: _title,
                  label: 'Title',
                  urduLabel: 'عنوان',
                  showLanguageToggle: true,
                  validator: (value) => (value?.trim().length ?? 0) < 3
                      ? 'Enter at least 3 characters. / کم از کم 3 حروف درج کریں۔'
                      : null,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _body,
                  label: 'Message',
                  urduLabel: 'پیغام',
                  showLanguageToggle: true,
                  minLines: 4,
                  maxLines: 8,
                  validator: (value) => (value?.trim().length ?? 0) < 10
                      ? 'Enter at least 10 characters. / کم از کم 10 حروف درج کریں۔'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _audience,
                  decoration: const InputDecoration(labelText: 'Audience'),
                  items: const [
                    DropdownMenuItem(
                      value: 'madrasas',
                      child: Text('Madrasas'),
                    ),
                    DropdownMenuItem(
                      value: 'hybrid',
                      child: Text('Hybrid institutions'),
                    ),
                    DropdownMenuItem(
                      value: 'teachers',
                      child: Text('Teachers'),
                    ),
                    DropdownMenuItem(
                      value: 'students',
                      child: Text('Students / Public'),
                    ),
                    DropdownMenuItem(value: 'all', child: Text('All users')),
                  ],
                  onChanged: (value) => setState(() => _audience = value!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('announcement-city-$_targetCityId'),
                  initialValue:
                      cityLocations.any(
                        (location) => location.id == _targetCityId,
                      )
                      ? _targetCityId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Notification city *',
                    helperText: 'Only accounts in this city will receive it.',
                  ),
                  items: cityLocations
                      .map(
                        (location) => DropdownMenuItem(
                          value: location.id,
                          child: Text(location.city ?? location.label),
                        ),
                      )
                      .toList(),
                  validator: (value) => value == null
                      ? 'Select the city to notify. / اطلاع کے لیے شہر منتخب کریں۔'
                      : null,
                  onChanged: (value) => setState(() => _targetCityId = value),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickSchedule,
                  icon: const Icon(Icons.schedule),
                  label: Text(
                    _scheduled == null
                        ? 'Choose schedule'
                        : AppDateFormatter.formatDateTime(_scheduled),
                  ),
                ),
                if (_submitError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _submitError!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        if (widget.existing == null)
          FilledButton.tonal(
            onPressed: _saving ? null : () => _submit(schedule: false),
            child: const Text('Send now'),
          ),
        FilledButton(
          onPressed: _saving ? null : () => _submit(schedule: true),
          child: const Text('Schedule'),
        ),
      ],
    );
  }
}
