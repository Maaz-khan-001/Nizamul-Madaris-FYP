import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/data/models/module2_dto.dart';
import '../../../tenant/presentation/widgets/tenant_layout.dart';
import '../../data/models/guardian_comm_dto.dart';
import '../providers/guardian_comm_notifier.dart';
import '../../../../core/utils/student_name_label.dart';
import '../../../../localization/app_strings.dart';
import '../widgets/guardian_consent_choice.dart';
import '../widgets/guardian_student_filter_bar.dart';
import '../guardian_communication_feedback.dart';
import '../../../../shared/widgets/form_pickers.dart';

class GuardianContactsScreen extends ConsumerStatefulWidget {
  const GuardianContactsScreen({super.key, this.initialStudentId});

  final String? initialStudentId;

  @override
  ConsumerState<GuardianContactsScreen> createState() =>
      _GuardianContactsScreenState();
}

class _GuardianContactsScreenState
    extends ConsumerState<GuardianContactsScreen> {
  String? _selectedStudentId;
  StudentDto? _selectedStudent;

  @override
  void initState() {
    super.initState();
    _selectedStudentId = widget.initialStudentId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_selectedStudentId != null) {
        ref
            .read(selectedStudentIdForContactsProvider.notifier)
            .select(_selectedStudentId);
      }
    });
  }

  void _onStudentSelected(StudentDto? student) {
    setState(() {
      _selectedStudent = student;
      _selectedStudentId = student?.id;
    });
    ref.read(selectedStudentIdForContactsProvider.notifier).select(student?.id);
  }

  void _openAddModal() {}

  void _openEditModal(GuardianContactDto contact) {}

  Future<void> _handleDeleteContact(GuardianContactDto contact) async {}

  Future<void> _handleSetPrimary(GuardianContactDto contact) async {}

  Future<void> _handleOptOutToggle(GuardianContactDto contact) async {}

  @override
  Widget build(BuildContext context) {
    final contactsAsync = ref.watch(guardianContactsProvider);
    final studentsAsync = ref.watch(guardianStudentListProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TenantSubpageHeader(
          fallbackRoute: Routes.tenantDashboard,
          titleEn: 'Guardian Contacts',
          titleUr: 'سرپرست رابطے',
          englishStyle: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          urduStyle: TextStyle(
            color: AppColors.primary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
        ),
        Expanded(
          child: TenantScreenScope(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(guardianStudentListProvider);
                await ref.read(guardianContactsProvider.notifier).refresh();
              },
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
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Guardian'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s4,
                            vertical: AppSpacing.s3,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        onPressed: _selectedStudentId != null
                            ? _openAddModal
                            : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),

                    const GuardianStudentFilterBar(),
                    const SizedBox(height: AppSpacing.s3),

                    _buildStudentSelector(studentsAsync),
                    const SizedBox(height: AppSpacing.s4),

                    if (_selectedStudent != null || _selectedStudentId != null)
                      _buildStudentInfoBanner(),

                    const SizedBox(height: AppSpacing.s4),

                    if (_selectedStudentId == null)
                      _buildSelectStudentPrompt()
                    else
                      contactsAsync.when(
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
                                  style: const TextStyle(
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => ref
                                    .read(guardianContactsProvider.notifier)
                                    .refresh(),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                        data: (contacts) {
                          final displayContacts = List<GuardianContactDto>.from(
                            contacts,
                          );

                          if (displayContacts.isEmpty) {
                            return _buildEmptyContactsState();
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                spacing: AppSpacing.s2,
                                runSpacing: AppSpacing.s2,
                                children: [
                                  Text(
                                    'Registered Contacts (${displayContacts.length})',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'درج شدہ سرپرست',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.s3),
                              ...displayContacts.map(
                                (c) => _buildContactCard(c),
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

  Widget _buildStudentSelector(
    AsyncValue<PagedList<StudentDto>> studentsAsync,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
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
              const Icon(Icons.school, size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpacing.s2),
              const Expanded(
                child: Text(
                  'Select Student / طالب علم منتخب کریں',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          studentsAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text(
              'Could not load students: $e',
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
            data: (paged) {
              final students = paged.items;
              final repeated = repeatedStudentNames(
                students.map((s) => s.fullName),
              );
              if (students.isEmpty &&
                  ref.watch(guardianStudentFilterProvider).isActive) {
                return Text(
                  AppStrings.guardianNoStudentsForFilter.ur,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.urduBody.copyWith(
                    color: AppColors.textSecondary,
                  ),
                );
              }
              if (students.isEmpty) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'No students are registered in this institution yet. Add a student before creating guardian contacts.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    OutlinedButton.icon(
                      onPressed: () => context.push(Routes.tenantStudentCreate),
                      icon: const Icon(Icons.person_add_alt_1_outlined),
                      label: const Text('Add Student'),
                    ),
                  ],
                );
              }

              if (_selectedStudent == null && _selectedStudentId != null) {
                final matched = students
                    .where((s) => s.id == _selectedStudentId)
                    .firstOrNull;
                if (matched != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() => _selectedStudent = matched);
                  });
                }
              }

              return DropdownButtonFormField<String>(
                initialValue: _selectedStudentId,
                isExpanded: true,
                decoration: InputDecoration(
                  hintText: 'Search or select a student by name / code...',
                  filled: true,
                  fillColor: AppColors.surfaceCanvas,
                  prefixIcon: const Icon(Icons.search, size: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: const BorderSide(
                      color: AppColors.borderDefault,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s3,
                    vertical: AppSpacing.s2,
                  ),
                ),
                items: students.map((s) {
                  final code = s.localStudentCode.isNotEmpty
                      ? ' (${s.localStudentCode})'
                      : '';
                  final label =
                      '${studentListName(name: s.fullName, fatherName: s.fatherName, gender: s.gender, repeated: repeated)}$code';
                  return DropdownMenuItem<String>(
                    value: s.id,
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  final chosen = students.where((s) => s.id == val).firstOrNull;
                  _onStudentSelected(chosen);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStudentInfoBanner() {
    final s = _selectedStudent;
    final name = s == null
        ? 'Selected Student'
        : studentListName(
            name: s.fullName,
            fatherName: s.fatherName,
            gender: s.gender,
            repeated: repeatedStudentNames(
              (ref.read(guardianStudentListProvider).asData?.value.items ??
                      const <StudentDto>[])
                  .map((x) => x.fullName),
            ),
          );
    final code = s?.localStudentCode ?? _selectedStudentId ?? '';
    final enrollment = s?.enrollments.firstOrNull;
    final track = enrollment?.trackType ?? 'General Track';
    final darja =
        enrollment?.darjaName ??
        enrollment?.schoolClassName ??
        s?.enrollmentStatus ??
        'Enrolled';

    final studentDetails = Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.primary,
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : 'S',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s1,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (code.isNotEmpty) ...[
                    const SizedBox(width: AppSpacing.s2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.borderDefault),
                      ),
                      child: Text(
                        code,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '$track • $darja',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final communicationLogButton = OutlinedButton.icon(
      icon: const Icon(Icons.history, size: 16),
      label: const Text('Comm Log'),
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      onPressed: () {
        context.push('${Routes.tenantCommLog}?studentId=$_selectedStudentId');
      },
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.primarySubtleBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 420) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                studentDetails,
                const SizedBox(height: AppSpacing.s3),
                communicationLogButton,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: studentDetails),
              const SizedBox(width: AppSpacing.s3),
              communicationLogButton,
            ],
          );
        },
      ),
    );
  }

  Widget _buildSelectStudentPrompt() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.s4),
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_search,
              size: 40,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          const Text(
            'Select a student to view and manage guardian contacts',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          const Text(
            'طالب علم منتخب کریں تاکہ سرپرستوں کی فہرست و ترجیحات ملاحظہ کی جا سکیں',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyContactsState() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.s4),
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.group_off_outlined,
              size: 40,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          const Text(
            'No Guardian Contacts Registered',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          const Text(
            'اس طالب علم کے لیے کوئی سرپرست درج نہیں ہے۔ برائے کرم رابطہ درج کریں۔',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s4),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Primary Guardian'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s5,
                vertical: AppSpacing.s3,
              ),
            ),
            onPressed: _openAddModal,
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(GuardianContactDto contact) {
    final isOptedOut = contact.isOptedOut;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: contact.isPrimary
              ? AppColors.primary.withValues(alpha: 0.5)
              : AppColors.borderDefault,
          width: contact.isPrimary ? 1.5 : 1.0,
        ),
        boxShadow: AppElevation.restingCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: contact.isPrimary
                      ? AppColors.primary
                      : AppColors.surfaceSunken,
                  child: Icon(
                    Icons.person,
                    color: contact.isPrimary
                        ? Colors.white
                        : AppColors.textSecondary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.s2,
                        runSpacing: AppSpacing.s1,
                        children: [
                          Text(
                            contact.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (contact.isPrimary)
                            const AppStatusBadge(
                              label: 'PRIMARY',
                              type: BadgeType.success,
                            ),
                          if (isOptedOut) ...[
                            const SizedBox(width: AppSpacing.s1),
                            const AppStatusBadge(
                              label: 'OPTED OUT',
                              type: BadgeType.error,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        contact.relationshipLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 20),
                  onSelected: (action) {
                    switch (action) {
                      case 'edit':
                        _openEditModal(contact);
                        break;
                      case 'whatsapp':
                        WhatsAppContactSheet.show(
                          context,
                          contact: contact,
                          studentName: _selectedStudent?.fullName,
                          studentCode: _selectedStudent?.localStudentCode,
                          previewLoader: contact.id.isEmpty
                              ? null
                              : (type) => ref
                                    .read(guardianCommRepositoryProvider)
                                    .getMessagePreview(
                                      studentId: contact.tenantStudentId,
                                      contactId: contact.id,
                                      type: type,
                                    ),
                          smsSender: contact.id.isEmpty
                              ? null
                              : (type, content) => ref
                                    .read(guardianCommRepositoryProvider)
                                    .sendSms(
                                      studentId: contact.tenantStudentId,
                                      contactId: contact.id,
                                      type: type,
                                      content: content,
                                    ),
                        );
                        break;
                      case 'primary':
                        _handleSetPrimary(contact);
                        break;
                      case 'opt_out':
                        _handleOptOutToggle(contact);
                        break;
                      case 'delete':
                        _handleDeleteContact(contact);
                        break;
                    }
                  },
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Edit Contact'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'whatsapp',
                      child: Row(
                        children: [
                          Icon(Icons.forum_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Message Guardian'),
                        ],
                      ),
                    ),
                    if (!contact.isPrimary)
                      const PopupMenuItem(
                        value: 'primary',
                        child: Row(
                          children: [
                            Icon(Icons.star_outline, size: 18),
                            SizedBox(width: 8),
                            Text('Set as Primary'),
                          ],
                        ),
                      ),
                    PopupMenuItem(
                      value: 'opt_out',
                      child: Row(
                        children: [
                          Icon(
                            isOptedOut
                                ? Icons.check_circle_outline
                                : Icons.block,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isOptedOut
                                ? 'Re-enroll (Opt In)'
                                : 'Record Opt-Out',
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: AppColors.error,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Delete Contact',
                            style: TextStyle(color: AppColors.error),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
            child: Wrap(
              spacing: AppSpacing.s4,
              runSpacing: AppSpacing.s2,
              children: [
                if (contact.phone != null && contact.phone!.isNotEmpty)
                  _buildContactPill(
                    icon: const Icon(
                      Icons.phone,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    text: contact.phone!,
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: contact.phone!));
                      AppToast.show(
                        context,
                        'Phone copied',
                        type: ToastType.success,
                      );
                    },
                  ),
                if (contact.effectiveWhatsapp.isNotEmpty)
                  _buildContactPill(
                    icon: const FaIcon(
                      FontAwesomeIcons.whatsapp,
                      size: 14,
                      color: Color(0xFF25D366),
                    ),
                    text: contact.effectiveWhatsapp,
                    color: const Color(0xFF25D366),
                    onTap: () {
                      WhatsAppContactSheet.show(
                        context,
                        contact: contact,
                        studentName: _selectedStudent?.fullName,
                        studentCode: _selectedStudent?.localStudentCode,
                        previewLoader: contact.id.isEmpty
                            ? null
                            : (type) => ref
                                  .read(guardianCommRepositoryProvider)
                                  .getMessagePreview(
                                    studentId: contact.tenantStudentId,
                                    contactId: contact.id,
                                    type: type,
                                  ),
                        smsSender: contact.id.isEmpty
                            ? null
                            : (type, content) => ref
                                  .read(guardianCommRepositoryProvider)
                                  .sendSms(
                                    studentId: contact.tenantStudentId,
                                    contactId: contact.id,
                                    type: type,
                                    content: content,
                                  ),
                      );
                    },
                  ),
                if (contact.email != null && contact.email!.isNotEmpty)
                  _buildContactPill(
                    icon: const Icon(
                      Icons.email_outlined,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    text: contact.email!,
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: contact.email!));
                      AppToast.show(
                        context,
                        'Email copied',
                        type: ToastType.success,
                      );
                    },
                  ),
              ],
            ),
          ),
          if ((contact.phone ?? '').isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4,
                AppSpacing.s3,
                AppSpacing.s4,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppStatusBadge(
                    label: !contact.consentRecorded
                        ? AppStrings.guardianConsentNotRecorded.en
                        : (isOptedOut
                              ? AppStrings.guardianConsentBlocked.en
                              : AppStrings.guardianConsentAllowed.en),
                    type: !contact.consentRecorded
                        ? BadgeType.warning
                        : (isOptedOut ? BadgeType.error : BadgeType.success),
                  ),
                  if (!contact.consentRecorded)
                    Text(
                      AppStrings.guardianConsentNotRecorded.ur,
                      textDirection: TextDirection.rtl,
                      style: AppTypography.urduLabel.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  if (contact.samePhoneStudents.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s2),
                    GuardianSiblingsNotice(students: contact.samePhoneStudents),
                  ],
                  if (contact.consentHistory.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s2),
                    GuardianConsentHistoryList(history: contact.consentHistory),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s3),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s3,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(AppRadius.lg),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Active Notifications / فعال اطلاعات:',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s1,
                  children: [
                    _buildSubscriptionChip(
                      'Monthly Summary',
                      contact.subscriptions.monthlySummary,
                      Icons.analytics_outlined,
                    ),
                    _buildSubscriptionChip(
                      'Absence Alert',
                      contact.subscriptions.absenceAlert,
                      Icons.event_busy_outlined,
                    ),
                    _buildSubscriptionChip(
                      'Fee Due Reminder',
                      contact.subscriptions.feeDueReminder,
                      Icons.receipt_long_outlined,
                    ),
                    _buildSubscriptionChip(
                      'Result Notification',
                      contact.subscriptions.resultNotification,
                      Icons.grade_outlined,
                    ),
                    _buildSubscriptionChip(
                      'Critical Alerts',
                      true,
                      Icons.gavel,
                      isLocked: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactPill({
    required Widget icon,
    required String text,
    Color? color,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surfaceSunken,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: color ?? AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionChip(
    String label,
    bool isSubscribed,
    IconData icon, {
    bool isLocked = false,
  }) {
    if (!isSubscribed && !isLocked) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isLocked
            ? AppColors.primary.withValues(alpha: 0.1)
            : AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: isLocked
              ? AppColors.primary.withValues(alpha: 0.3)
              : AppColors.borderDefault,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 11,
            color: isLocked ? AppColors.primary : AppColors.textSecondary,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isLocked ? FontWeight.bold : FontWeight.w500,
                color: isLocked ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
