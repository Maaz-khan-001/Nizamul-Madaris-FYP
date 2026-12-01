import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_app/app/route_guards.dart';
import 'package:flutter_app/core/utils/date_formatter.dart';
import 'package:flutter_app/core/utils/location_reference.dart';
import 'package:flutter_app/providers/app_providers.dart';
import 'package:flutter_app/providers/platform_providers.dart';
import 'package:flutter_app/shared/widgets/ui/ui.dart';
import 'package:flutter_app/theme/app_theme_tokens.dart';
import 'package:flutter_app/features/tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/notification_event_dto.dart';
import '../notification_event_feedback.dart';
import '../providers/notification_event_providers.dart';

class TenantEventsScreen extends ConsumerStatefulWidget {
  const TenantEventsScreen({super.key});

  @override
  ConsumerState<TenantEventsScreen> createState() => _TenantEventsScreenState();
}

class _TenantEventsScreenState extends ConsumerState<TenantEventsScreen> {
  String? _status;
  String _query = '';
  final Set<String> _busyEventIds = {};

  TenantEventFilter get _filter =>
      TenantEventFilter(status: _status, query: _query);

  Future<void> _changeStatus(TenantEventDto event, String status) async {}

  Future<void> _pin(TenantEventDto event) async {}

  @override
  Widget build(BuildContext context) {
    final canManage = ref.watch(rbacProvider).isOwnerAdmin;
    final events = ref.watch(tenantEventListProvider(_filter));
    final compactNotice =
        MediaQuery.sizeOf(context).width < 420 ||
        MediaQuery.textScalerOf(context).scale(13) > 18;
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () => context.push(Routes.tenantEventCreate),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create event'),
            )
          : null,
      body: Column(
        children: [
          TenantSubpageHeader(
            fallbackRoute: Routes.tenantDashboard,
            titleEn: 'Events & Announcements',
            titleUr: 'تقریبات اور اعلانات',
          ),
          Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxHeight: compactNotice ? 160 : double.infinity,
            ),
            color: AppColors.warning.withValues(alpha: .10),
            padding: const EdgeInsets.all(12),
            child: const SingleChildScrollView(
              child: Column(
                children: [
                  Text(
                    'تقریبات بغیر پیشگی منظوری کے براہ راست شائع ہوتی ہیں۔ صرف درست، قانونی، باعزت اور پلیٹ فارم کے قواعد کے مطابق معلومات شائع کریں۔',
                    textAlign: TextAlign.center,
                    style: AppTypography.urduBody,
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Search by title / عنوان سے تلاش کریں',
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final entry in const {
                  null: 'All',
                  'draft': 'Draft',
                  'published': 'Published',
                  'archived': 'Archived',
                  'removed': 'Removed',
                }.entries) ...[
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: _status == entry.key,
                    onSelected: (_) => setState(() => _status = entry.key),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: events.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) {
                final feedback = NotificationEventFeedback.load(
                  error,
                  resourceEn: 'events',
                  resourceUr: 'تقریبات',
                );
                return SingleChildScrollView(
                  child: AppErrorState(
                    title: feedback.title,
                    subtitle: feedback.subtitle,
                    onRetry: () =>
                        ref.invalidate(tenantEventListProvider(_filter)),
                  ),
                );
              },
              data: (page) => page.items.isEmpty
                  ? SingleChildScrollView(
                      child: AppEmptyState(
                        icon: Icons.event_busy_outlined,
                        title: _status != null || _query.trim().isNotEmpty
                            ? 'No matching events / کوئی متعلقہ تقریب نہیں'
                            : 'No events yet / ابھی کوئی تقریب نہیں',
                        subtitle: _status != null || _query.trim().isNotEmpty
                            ? 'Change the search or selected filter. / تلاش یا منتخب فلٹر تبدیل کریں۔'
                            : 'Create your first event or announcement to reach students and the public. / طلبہ اور عوام تک پہنچنے کے لیے پہلی تقریب یا اعلان بنائیں۔',
                        actionLabel: canManage
                            ? 'Create event / نئی تقریب بنائیں'
                            : null,
                        onAction: canManage
                            ? () => context.push(Routes.tenantEventCreate)
                            : null,
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async =>
                          ref.invalidate(tenantEventListProvider),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: page.items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          final event = page.items[index];
                          return _EventCard(
                            event: event,
                            institutionName: null,
                            onTap: () => context.push(
                              Routes.tenantEventDetail(event.id),
                            ),
                            menu: canManage && !_busyEventIds.contains(event.id)
                                ? PopupMenuButton<String>(
                                    onSelected: (action) {
                                      if (action == 'edit') {
                                        context.push(
                                          Routes.tenantEventEdit(event.id),
                                        );
                                      } else if (action == 'pin') {
                                        _pin(event);
                                      } else {
                                        _changeStatus(event, action);
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      if (event.canEdit)
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Text('Edit'),
                                        ),
                                      if (event.isPublished)
                                        const PopupMenuItem(
                                          value: 'pin',
                                          child: Text('Pin'),
                                        ),
                                      if (event.status == 'published' ||
                                          event.status == 'draft')
                                        const PopupMenuItem(
                                          value: 'archived',
                                          child: Text('Archive'),
                                        ),
                                      if (event.status == 'draft' ||
                                          event.status == 'archived')
                                        const PopupMenuItem(
                                          value: 'deleted',
                                          child: Text('Delete'),
                                        ),
                                    ],
                                  )
                                : null,
                          );
                        },
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class TenantEventEditorScreen extends ConsumerStatefulWidget {
  const TenantEventEditorScreen({super.key, this.eventId});
  final String? eventId;

  @override
  ConsumerState<TenantEventEditorScreen> createState() =>
      _TenantEventEditorScreenState();
}

class _TenantEventEditorScreenState
    extends ConsumerState<TenantEventEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _link = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  String _locationType = 'physical';
  String _audience = 'open_to_all';
  String? _targetCityId;
  bool _compliance = false;
  bool _saving = false;

  String? _originalStatus;

  String _attemptedStatus = 'draft';
  String? _submitError;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    _link.dispose();
    super.dispose();
  }

  void _load(TenantEventDto event) {}

  Future<void> _save(String status) async {}

  @override
  Widget build(BuildContext context) {
    final existing = widget.eventId == null
        ? const AsyncValue<TenantEventDto?>.data(null)
        : ref
              .watch(eventDetailProvider(widget.eventId!))
              .whenData((value) => value);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: existing.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final feedback = NotificationEventFeedback.load(
            error,
            resourceEn: 'event',
            resourceUr: 'تقریب',
          );
          return AppErrorState(
            title: feedback.title,
            subtitle: feedback.subtitle,
            onRetry: () => ref.invalidate(eventDetailProvider(widget.eventId!)),
          );
        },
        data: (event) {
          if (event != null) _load(event);
          final cityLocations = uniqueCityLocations(
            ref
                    .watch(registrationReferenceDataProvider)
                    .asData
                    ?.value
                    .locations ??
                const [],
          );
          final currentStatus = event?.status ?? 'draft';
          if (currentStatus == 'removed') {
            return Column(
              children: [
                const TenantSubpageHeader(
                  fallbackRoute: Routes.tenantEvents,
                  titleEn: 'Event Removed',
                  titleUr: 'تقریب ہٹا دی گئی',
                ),
                const Expanded(
                  child: AppEmptyState(
                    icon: Icons.block_outlined,
                    title:
                        'This event cannot be edited / اس تقریب میں ترمیم نہیں ہو سکتی',
                    subtitle:
                        'Removed content can only be reviewed by a platform moderator. / ہٹائے گئے مواد کا جائزہ صرف پلیٹ فارم ناظم لے سکتا ہے۔',
                  ),
                ),
              ],
            );
          }
          return Column(
            children: [
              TenantSubpageHeader(
                fallbackRoute: Routes.tenantEvents,
                titleEn: widget.eventId == null ? 'Create Event' : 'Edit Event',
                titleUr: widget.eventId == null
                    ? 'تقریب بنائیں'
                    : 'تقریب میں ترمیم',
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      TextFormField(
                        controller: _title,
                        maxLength: 200,
                        decoration: const InputDecoration(
                          labelText: 'Event title *',
                        ),
                        validator: (value) => (value?.trim().length ?? 0) < 3
                            ? 'Enter at least 3 characters. / کم از کم 3 حروف درج کریں۔'
                            : null,
                      ),
                      AppTextField(
                        controller: _description,
                        label: 'Description',
                        urduLabel: 'تفصیل *',
                        showLanguageToggle: true,
                        maxLength: 5000,
                        minLines: 4,
                        maxLines: 8,
                        validator: (value) =>
                            _attemptedStatus == 'published' &&
                                (value?.trim().length ?? 0) < 10
                            ? 'Enter at least 10 characters. / کم از کم 10 حروف درج کریں۔'
                            : null,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final value = await Future<dynamic>.value();
                                if (value != null) {
                                  setState(() => _date = value);
                                }
                              },
                              icon: const Icon(Icons.calendar_month_outlined),
                              label: Text(
                                _date == null
                                    ? 'Select date'
                                    : AppDateFormatter.formatDate(_date),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final value = await Future<dynamic>.value();
                                if (value != null) {
                                  setState(() => _time = value);
                                }
                              },
                              icon: const Icon(Icons.schedule_outlined),
                              label: Text(
                                _time?.format(context) ?? 'Select time',
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_attemptedStatus == 'published' &&
                          (_date == null || _time == null))
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Select both date and time. / تاریخ اور وقت کا انتخاب کریں۔',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _locationType,
                        decoration: const InputDecoration(
                          labelText: 'Location type',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'physical',
                            child: Text('Physical'),
                          ),
                          DropdownMenuItem(
                            value: 'online',
                            child: Text('Online'),
                          ),
                          DropdownMenuItem(
                            value: 'not_applicable',
                            child: Text('Not applicable'),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _locationType = value!),
                      ),
                      const SizedBox(height: 12),
                      if (_locationType == 'physical')
                        TextFormField(
                          controller: _location,
                          decoration: const InputDecoration(
                            labelText: 'Location / مقام *',
                          ),
                          validator: (value) =>
                              _attemptedStatus == 'published' &&
                                  (value?.trim().isEmpty ?? true)
                              ? 'Enter the event location. / تقریب کا مقام درج کریں۔'
                              : null,
                        ),
                      if (_locationType == 'online')
                        TextFormField(
                          controller: _link,
                          keyboardType: TextInputType.url,
                          decoration: const InputDecoration(
                            labelText: 'Event link *',
                          ),
                          validator: (value) {
                            if (_attemptedStatus != 'published') return null;
                            final uri = Uri.tryParse(value?.trim() ?? '');
                            if (uri == null ||
                                !uri.hasAuthority ||
                                (uri.scheme != 'https' &&
                                    uri.scheme != 'http')) {
                              return 'Enter a valid http or https link. / درست ویب لنک درج کریں۔';
                            }
                            return null;
                          },
                        ),
                      const SizedBox(height: 12),
                      AppSearchableDropdown<String>(
                        key: ValueKey('event-city-$_targetCityId'),
                        label: 'Notification city *',
                        urduLabel: 'اطلاع کا شہر *',
                        value:
                            cityLocations.any(
                              (location) => location.id == _targetCityId,
                            )
                            ? _targetCityId
                            : null,
                        items: cityLocations
                            .map((location) => location.id)
                            .toList(),
                        itemLabel: (id) {
                          final location = cityLocations.firstWhere(
                            (loc) => loc.id == id,
                          );
                          return location.city ?? location.label;
                        },
                        validator: (value) =>
                            _attemptedStatus == 'published' && value == null
                            ? 'Select the city to notify. / اطلاع کے لیے شہر منتخب کریں۔'
                            : null,
                        onChanged: (value) =>
                            setState(() => _targetCityId = value),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0, left: 12.0),
                        child: Text(
                          'Only users in this city will be notified.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _audience,
                        decoration: const InputDecoration(
                          labelText: 'Audience',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'open_to_all',
                            child: Text('Open to all'),
                          ),
                          DropdownMenuItem(
                            value: 'enrolled_students_only',
                            child: Text('Enrolled students only'),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _audience = value!),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _compliance,
                        onChanged: (value) =>
                            setState(() => _compliance = value ?? false),
                        title: const Text(
                          'میں تصدیق کرتا ہوں کہ یہ مواد درست، قانونی اور ادارے سے منظور شدہ ہے۔',
                        ),
                      ),
                      if (_attemptedStatus == 'published' &&
                          (_originalStatus == null ||
                              _originalStatus == 'draft') &&
                          !_compliance)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Please accept the terms. / براہ کرم شرائط تسلیم کریں۔',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      if (_submitError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _submitError!,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (currentStatus != 'published') ...[
                            Expanded(
                              child: AppOutlineButton(
                                onPressed: _saving
                                    ? null
                                    : () => _save(
                                        currentStatus == 'archived'
                                            ? 'archived'
                                            : 'draft',
                                      ),
                                label: currentStatus == 'archived'
                                    ? 'Save archived'
                                    : 'Save draft',
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: AppPrimaryButton(
                              onPressed: _saving
                                  ? null
                                  : () => _save('published'),
                              icon: Icon(
                                currentStatus == 'published'
                                    ? Icons.save_outlined
                                    : Icons.publish_rounded,
                                size: 18,
                              ),
                              label: _saving
                                  ? 'Saving...'
                                  : currentStatus == 'published'
                                  ? 'Save changes'
                                  : currentStatus == 'archived'
                                  ? 'Republish'
                                  : 'Publish',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class PublicEventDetailScreen extends ConsumerStatefulWidget {
  const PublicEventDetailScreen({
    super.key,
    required this.eventId,
    this.inStudentShell = false,
    this.shellFallbackRoute,
  });
  final String eventId;
  final bool inStudentShell;

  final String? shellFallbackRoute;

  @override
  ConsumerState<PublicEventDetailScreen> createState() =>
      _PublicEventDetailScreenState();
}

class _PublicEventDetailScreenState
    extends ConsumerState<PublicEventDetailScreen> {
  String? _busyInteraction;

  Future<void> _interact(String type) async {}

  @override
  Widget build(BuildContext context) {
    final event = ref.watch(eventDetailProvider(widget.eventId));
    final content = event.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) {
        final feedback = NotificationEventFeedback.load(
          error,
          resourceEn: 'event',
          resourceUr: 'تقریب',
        );
        return AppErrorState(
          title: feedback.title,
          subtitle: feedback.subtitle,
          onRetry: () => ref.invalidate(eventDetailProvider(widget.eventId)),
        );
      },
      data: (item) => ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4,
          AppSpacing.s4,
          AppSpacing.s4,
          AppSpacing.s8,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _EventOverviewCard(item: item),
                  const SizedBox(height: AppSpacing.s4),
                  _EventActionsCard(
                    item: item,
                    busyInteraction: _busyInteraction,
                    onInteraction: _interact,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (widget.inStudentShell || widget.shellFallbackRoute != null) {
      return Column(
        children: [
          TenantSubpageHeader(
            fallbackRoute: widget.shellFallbackRoute ?? Routes.studentEvents,
            titleEn: 'Event details',
            titleUr: 'تقریب کی تفصیل',
            trailing: IconButton(
              tooltip: 'Share',
              onPressed: event.hasValue
                  ? () => SharePlus.instance.share(
                      ShareParams(
                        text: _shareText(event.value),
                        subject: event.value?.title,
                      ),
                    )
                  : null,
              icon: const Icon(Icons.share_outlined),
            ),
          ),
          Expanded(child: content),
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceDefault,
        surfaceTintColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Event details',
              style: AppTypography.h4.copyWith(color: AppColors.textPrimary),
            ),
            Text(
              'تقریب کی تفصیل',
              style: AppTypography.urduLabel.copyWith(
                color: AppColors.textSecondary,
              ),
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Share',
            onPressed: event.hasValue
                ? () => SharePlus.instance.share(
                    ShareParams(
                      text: _shareText(event.value),
                      subject: event.value?.title,
                    ),
                  )
                : null,
            icon: const Icon(Icons.share_outlined),
          ),
          const SizedBox(width: AppSpacing.s2),
        ],
      ),
      body: content,
    );
  }

  String _shareText(TenantEventDto? item) {
    return '';
  }
}

class _EventOverviewCard extends StatelessWidget {
  const _EventOverviewCard({required this.item});

  final TenantEventDto item;

  @override
  Widget build(BuildContext context) {
    final hasLink =
        item.locationType == 'online' && item.eventLink?.isNotEmpty == true;
    return AppCard(
      floating: true,
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: const Icon(
                  Icons.event_available_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Text(
                  item.title,
                  style: AppTypography.h2.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (item.isPinned) ...[
                const SizedBox(width: AppSpacing.s2),
                const AppStatusBadge(label: 'Pinned', type: BadgeType.info),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.s5),
          Wrap(
            spacing: AppSpacing.s3,
            runSpacing: AppSpacing.s3,
            children: [
              _EventMetaItem(
                icon: Icons.calendar_today_outlined,
                label: 'Date',
                value: item.eventDate == null
                    ? 'Date not specified'
                    : AppDateFormatter.formatDate(item.eventDate),
              ),
              _EventMetaItem(
                icon: Icons.location_city_outlined,
                label: 'Notification city',
                value: item.targetCityName ?? 'Not specified',
              ),
              _EventMetaItem(
                icon: Icons.schedule_rounded,
                label: 'Time',
                value: item.eventTime == null || item.eventTime!.isEmpty
                    ? 'Time not specified'
                    : item.displayTime,
              ),
              _EventMetaItem(
                icon: item.locationType == 'online'
                    ? Icons.videocam_outlined
                    : Icons.location_on_outlined,
                label: 'Location',
                value: item.locationType == 'online'
                    ? 'Online event'
                    : (item.locationText?.isNotEmpty == true
                          ? item.locationText!
                          : 'Not applicable'),
              ),
              _EventMetaItem(
                icon: Icons.groups_outlined,
                label: 'Audience',
                value: item.audience == 'open_to_all'
                    ? 'Open to all'
                    : 'Enrolled students',
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.s5),
            child: Divider(height: 1, color: AppColors.borderDefault),
          ),
          Text('About this event', style: AppTypography.h5),
          const SizedBox(height: AppSpacing.s2),
          Text(
            item.description.isEmpty
                ? 'No description has been provided.'
                : item.description,
            style: AppTypography.bodyLarge.copyWith(
              color: AppColors.textSecondary,
              height: 1.55,
            ),
          ),
          if (hasLink) ...[
            const SizedBox(height: AppSpacing.s5),
            Align(
              alignment: Alignment.centerLeft,
              child: AppPrimaryButton(
                label: 'Open event link',
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                onPressed: () async {
                  final uri = Uri.tryParse(item.eventLink!);
                  final valid =
                      uri != null &&
                      uri.hasAuthority &&
                      (uri.scheme == 'https' || uri.scheme == 'http');
                  final opened =
                      valid &&
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                  if (!opened && context.mounted) {
                    AppToast.show(
                      context,
                      'Event link could not be opened. / تقریب کا لنک نہیں کھل سکا۔',
                      type: ToastType.error,
                    );
                  }
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EventMetaItem extends StatelessWidget {
  const _EventMetaItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 172, maxWidth: 260),
    padding: const EdgeInsets.all(AppSpacing.s3),
    decoration: BoxDecoration(
      color: AppColors.surfaceCanvas,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: AppColors.borderDefault),
    ),
    child: Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: AppSpacing.s2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _EventActionsCard extends StatelessWidget {
  const _EventActionsCard({
    required this.item,
    required this.busyInteraction,
    required this.onInteraction,
  });

  final TenantEventDto item;
  final String? busyInteraction;
  final ValueChanged<String> onInteraction;

  @override
  Widget build(BuildContext context) {
    final interactions = item.userInteractions.toSet();
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Event actions', style: AppTypography.h5),
          const SizedBox(height: AppSpacing.s1),
          Text(
            'Save this event, manage alerts, or share feedback.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              _EventAction(
                key: const Key('event-action-upvote'),
                icon: Icons.thumb_up_outlined,
                selectedIcon: Icons.thumb_up_rounded,
                label: '${item.engagement.upvotes}',
                selected: interactions.contains('upvote'),
                loading: busyInteraction == 'upvote',
                onTap: busyInteraction == null
                    ? () => onInteraction('upvote')
                    : null,
              ),
              _EventAction(
                key: const Key('event-action-downvote'),
                icon: Icons.thumb_down_outlined,
                selectedIcon: Icons.thumb_down_rounded,
                label: '${item.engagement.downvotes}',
                selected: interactions.contains('downvote'),
                loading: busyInteraction == 'downvote',
                onTap: busyInteraction == null
                    ? () => onInteraction('downvote')
                    : null,
              ),
              _EventAction(
                key: const Key('event-action-save'),
                icon: Icons.bookmark_outline_rounded,
                selectedIcon: Icons.bookmark_rounded,
                label: interactions.contains('save') ? 'Saved' : 'Save',
                selected: interactions.contains('save'),
                loading: busyInteraction == 'save',
                onTap: busyInteraction == null && !interactions.contains('save')
                    ? () => onInteraction('save')
                    : null,
              ),
              _EventAction(
                key: const Key('event-action-mute'),
                icon: Icons.notifications_off_outlined,
                selectedIcon: Icons.notifications_off_rounded,
                label: interactions.contains('mute') ? 'Muted' : 'Mute',
                selected: interactions.contains('mute'),
                loading: busyInteraction == 'mute',
                onTap: busyInteraction == null && !interactions.contains('mute')
                    ? () => onInteraction('mute')
                    : null,
              ),
              _EventAction(
                key: const Key('event-action-report'),
                icon: Icons.flag_outlined,
                selectedIcon: Icons.flag_rounded,
                label: interactions.contains('report') ? 'Reported' : 'Report',
                selected: interactions.contains('report'),
                loading: busyInteraction == 'report',
                destructive: true,
                onTap:
                    busyInteraction == null && !interactions.contains('report')
                    ? () => onInteraction('report')
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PublicEventFeedScreen extends ConsumerStatefulWidget {
  const PublicEventFeedScreen({super.key, this.inStudentShell = false});

  final bool inStudentShell;
  @override
  ConsumerState<PublicEventFeedScreen> createState() =>
      _PublicEventFeedScreenState();
}

class _PublicEventFeedScreenState extends ConsumerState<PublicEventFeedScreen> {
  bool _favouritesOnly = true;
  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(publicEventFeedProvider(_favouritesOnly));
    return Column(
      children: [
        const TenantSubpageHeader(
          fallbackRoute: Routes.studentDashboard,
          titleEn: 'Events & Announcements',
          titleUr: 'تقریبات اور اعلانات',
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: true, label: Text('Favourited')),
              ButtonSegment(value: false, label: Text('All institutions')),
            ],
            selected: {_favouritesOnly},
            onSelectionChanged: (value) =>
                setState(() => _favouritesOnly = value.first),
          ),
        ),
        Expanded(
          child: feed.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) {
              final feedback = NotificationEventFeedback.load(
                error,
                resourceEn: 'event feed',
                resourceUr: 'تقریبات کی فہرست',
              );
              return AppErrorState(
                title: feedback.title,
                subtitle: feedback.subtitle,
                onRetry: () =>
                    ref.invalidate(publicEventFeedProvider(_favouritesOnly)),
              );
            },
            data: (state) => state.items.isEmpty
                ? SingleChildScrollView(
                    child: AppEmptyState(
                      icon: Icons.event_outlined,
                      title: _favouritesOnly
                          ? 'No events from favourites / پسندیدہ اداروں کی کوئی تقریب نہیں'
                          : 'No upcoming events / کوئی آنے والی تقریب نہیں',
                      subtitle: _favouritesOnly
                          ? 'Favourite institutions to see their announcements here. / اداروں کو پسندیدہ بنائیں تاکہ ان کے اعلانات یہاں نظر آئیں۔'
                          : 'No published events are available right now. / اس وقت کوئی شائع شدہ تقریب دستیاب نہیں۔',
                    ),
                  )
                : Column(
                    children: [
                      if (state.isPartial)
                        Container(
                          width: double.infinity,
                          color: AppColors.warningSubtle,
                          padding: const EdgeInsets.all(AppSpacing.s3),
                          child: const Text(
                            'Some institutions could not be loaded. Pull to retry. / کچھ اداروں کی تقریبات لوڈ نہیں ہو سکیں۔ دوبارہ کوشش کے لیے نیچے کھینچیں۔',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmall,
                          ),
                        ),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () async => ref.invalidate(
                            publicEventFeedProvider(_favouritesOnly),
                          ),
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                            itemCount: state.items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, index) => _EventCard(
                              event: state.items[index].event,
                              institutionName:
                                  state.items[index].institutionName,
                              onTap: () => context.push(
                                widget.inStudentShell
                                    ? Routes.studentEventDetail(
                                        state.items[index].event.id,
                                      )
                                    : Routes.publicEvent(
                                        state.items[index].event.id,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.onTap,
    this.institutionName,
    this.menu,
  });
  final TenantEventDto event;
  final String? institutionName;
  final VoidCallback onTap;
  final Widget? menu;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 54,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    event.eventDate == null ? '--' : '${event.eventDate!.day}',
                    style: AppTypography.h4.copyWith(color: AppColors.primary),
                  ),
                  Text(
                    event.eventDate == null
                        ? ''
                        : AppDateFormatter.formatDate(
                            event.eventDate,
                          ).split(' ')[1].toUpperCase(),
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (institutionName != null)
                    Text(
                      institutionName!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    [
                      if (event.eventTime != null) event.displayTime,
                      if (event.locationText != null) event.locationText!,
                    ].join(' • '),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      Chip(
                        label: Text(event.status),
                        visualDensity: VisualDensity.compact,
                      ),
                      if (event.isPinned)
                        const Chip(
                          label: Text('Pinned'),
                          avatar: Icon(Icons.push_pin, size: 14),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            ?menu,
          ],
        ),
      ),
    ),
  );
}

class _EventAction extends StatelessWidget {
  const _EventAction({
    super.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.loading,
    required this.onTap,
    this.destructive = false,
  });
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final bool loading;
  final bool destructive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = destructive
        ? AppColors.error
        : selected
        ? AppColors.primary
        : AppColors.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      child: OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppDimensions.touchTargetMin),
          foregroundColor: color,
          backgroundColor: selected
              ? (destructive ? AppColors.errorSubtle : AppColors.primarySubtle)
              : AppColors.surfaceDefault,
          side: BorderSide(
            color: selected
                ? color.withValues(alpha: .45)
                : AppColors.borderDefault,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        icon: loading
            ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: color),
              )
            : Icon(selected ? selectedIcon : icon, size: 18),
        label: Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: onTap == null && !selected ? AppColors.disabledText : color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
