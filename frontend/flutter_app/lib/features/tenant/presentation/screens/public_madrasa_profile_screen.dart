import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/enums/app_enums.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/board_name.dart';
import '../../../../providers/app_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../search/data/models/discovery_dto.dart';
import '../../../search/presentation/providers/discovery_providers.dart';
import '../../../notifications_events/presentation/providers/notification_event_providers.dart';
import '../../../../app/route_guards.dart';
import '../../data/models/madrasa_profile_dto.dart';
import '../../data/models/module2_dto.dart';
import '../providers/module2_notifier.dart';
import '../providers/tenant_notifier.dart';
import '../widgets/tenant_dashboard_widgets.dart';
import '../widgets/tenant_chrome.dart';
import '../widgets/tenant_drawer.dart';
import '../widgets/tenant_institution_avatar.dart';
import '../widgets/tenant_layout.dart';

class PublicMadrasaProfileScreen extends ConsumerWidget {
  const PublicMadrasaProfileScreen({
    super.key,
    required this.tenantId,
    this.inStudentShell = false,
  });

  final String tenantId;
  final bool inStudentShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discoveryDetailAsync = ref.watch(
      publicMadrasaDetailProvider(tenantId),
    );
    final tenantProfileAsync = ref.watch(tenantProfileProvider);
    final analyticsAsync = ref.watch(tenantAnalyticsProvider);
    final staffAsync = ref.watch(staffListProvider);
    final syllabusAsync = ref.watch(tenantSyllabusProvider);
    final refsAsync = ref.watch(registrationReferenceDataProvider);

    Future<void> onRefresh() async {
      ref.invalidate(publicMadrasaDetailProvider(tenantId));
      ref.invalidate(tenantProfileProvider);
      ref.invalidate(tenantAnalyticsProvider);
      ref.invalidate(staffListProvider);
      ref.invalidate(tenantSyllabusProvider);
      ref.invalidate(registrationReferenceDataProvider);
      await Future.wait([
        ref
            .read(publicMadrasaDetailProvider(tenantId).future)
            .catchError((_) => const PublicMadrasaDto.empty()),
        ref.read(tenantProfileProvider.future).catchError((_) => null),
        ref
            .read(registrationReferenceDataProvider.future)
            .catchError(
              (_) => const RegistrationReferenceData(
                locations: [],
                maslak: [],
                categories: [],
                subjects: [],
                programmes: [],
                darjaLevels: [],
                boards: [],
              ),
            ),
      ]);
    }

    final recognizedBoards =
        refsAsync.asData?.value.boards ?? const <ReferenceItemDto>[];
    final availableDarjas =
        refsAsync.asData?.value.darjaLevels ?? const <DarjaReferenceDto>[];
    final subjectNames = {
      for (final subject
          in refsAsync.asData?.value.subjects ?? const <ReferenceItemDto>[])
        subject.id: subject.localizedTitle,
    };

    if (discoveryDetailAsync.hasValue &&
        discoveryDetailAsync.value != null &&
        discoveryDetailAsync.value!.tenantId.isNotEmpty) {
      final publicDto = discoveryDetailAsync.value!;
      return _buildScaffold(
        context: context,
        ref: ref,
        onRefresh: onRefresh,
        child: _PublicProfileBody(
          publicData: publicDto,
          recognizedBoards: recognizedBoards,
          availableDarjas: availableDarjas,
        ),
      );
    }

    final tenantProfile = tenantProfileAsync.asData?.value;
    if (tenantProfile != null && tenantProfile.tenantId == tenantId) {
      final analytics = analyticsAsync.asData?.value;
      final staff = (staffAsync.asData?.value.items ?? const [])
          .where(
            (s) => s.publicVisibility && s.status.toLowerCase() == 'active',
          )
          .toList();
      final syllabus = syllabusAsync.asData?.value ?? const [];

      return _buildScaffold(
        context: context,
        ref: ref,
        onRefresh: onRefresh,
        child: _PublicProfileBody(
          profile: tenantProfile,
          analytics: analytics,
          publicStaff: staff,
          syllabus: syllabus,
          subjectNames: subjectNames,
          recognizedBoards: recognizedBoards,
          availableDarjas: availableDarjas,
        ),
      );
    }

    if ((discoveryDetailAsync.isLoading || tenantProfileAsync.isLoading) &&
        !discoveryDetailAsync.hasValue &&
        !tenantProfileAsync.hasValue) {
      return _buildScaffold(
        context: context,
        ref: ref,
        onRefresh: onRefresh,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final error = discoveryDetailAsync.error ?? tenantProfileAsync.error;
    return _buildScaffold(
      context: context,
      ref: ref,
      onRefresh: onRefresh,
      child: AppErrorState(
        title: 'Profile unavailable',
        subtitle: error != null
            ? '$error'
            : 'This public profile is not available or could not be loaded. Please try again.',
        onRetry: onRefresh,
      ),
    );
  }

  Widget _buildScaffold({
    required BuildContext context,
    required WidgetRef ref,
    required Future<void> Function() onRefresh,
    required Widget child,
  }) {
    final auth = ref.watch(authStateProvider).asData?.value;
    final isTenantStaff =
        auth is Authenticated && auth.user.hasTenantStaffAccess;
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: isTenantStaff ? const TenantDrawer() : null,
      body: Column(
        children: [
          if (isTenantStaff && !inStudentShell) const TenantChrome(),
          TenantSubpageHeader(
            fallbackRoute: inStudentShell
                ? Routes.studentExplore
                : isTenantStaff
                ? Routes.tenantDashboard
                : Routes.publicExplore,
            titleEn: 'Madrasa Profile',
            titleUr: 'مدرسہ پروفائل',
          ),
          Expanded(
            child: TenantScrollBody(onRefresh: onRefresh, child: child),
          ),
        ],
      ),
      bottomNavigationBar: isTenantStaff && !inStudentShell
          ? _TenantProfileBottomNavigation()
          : null,
    );
  }
}

class _TenantProfileBottomNavigation extends StatelessWidget {
  const _TenantProfileBottomNavigation();

  static const _tabs = [
    (
      Icons.dashboard_outlined,
      Icons.dashboard,
      'Dashboard',
      Routes.tenantDashboard,
    ),
    (Icons.school_outlined, Icons.school, 'Students', Routes.tenantStudents),
    (Icons.badge_outlined, Icons.badge, 'Staff', Routes.tenantStaff),
    (Icons.work_outline, Icons.work, 'Jobs', Routes.tenantJobs),
    (Icons.person_outline, Icons.person, 'Profile', Routes.tenantProfile),
  ];

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: AppColors.background,
      boxShadow: [
        BoxShadow(
          color: Color(0x14161B1A),
          blurRadius: 16,
          offset: Offset(0, -4),
        ),
      ],
    ),
    child: BottomNavigationBar(
      currentIndex: 4,
      elevation: 0,
      backgroundColor: AppColors.background,
      onTap: (index) => context.go(_tabs[index].$4),
      items: _tabs
          .map(
            (tab) => BottomNavigationBarItem(
              icon: Icon(tab.$1),
              activeIcon: Icon(tab.$2),
              label: tab.$3,
            ),
          )
          .toList(),
    ),
  );
}

class _PublicSectionCard extends StatelessWidget {
  const _PublicSectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(padding: const EdgeInsets.all(AppSpacing.s5), child: child);
  }
}

class _PublicSectionHeader extends StatelessWidget {
  const _PublicSectionHeader({
    required this.english,
    required this.urdu,
    this.trailing,
  });

  final String english;
  final String urdu;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BilingualSectionTitle(english: english, urdu: urdu, trailing: trailing),
        const SizedBox(height: AppSpacing.s3),
        const Divider(color: AppColors.borderStrong, height: 1, thickness: 1),
      ],
    );
  }
}

String? _resolveUrduName(String name, [String? urduDescription]) {
  return null;
}

class _PublicProfileBody extends StatelessWidget {
  const _PublicProfileBody({
    this.publicData,
    this.profile,
    this.analytics,
    this.publicStaff = const [],
    this.syllabus = const [],
    this.subjectNames = const {},
    this.recognizedBoards = const [],
    this.availableDarjas = const [],
  });

  final PublicMadrasaDto? publicData;
  final MadrasaProfileDto? profile;
  final TenantAnalyticsDto? analytics;
  final List<StaffAppointmentDto> publicStaff;
  final List<SyllabusDocumentDto> syllabus;
  final Map<String, String> subjectNames;
  final List<ReferenceItemDto> recognizedBoards;
  final List<DarjaReferenceDto> availableDarjas;

  bool get _canShowContact {
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final String publicName;
    final String? urduName;
    final String? logoUrl;
    final bool identityVerified;
    final dynamic visibilityStatus;
    final bool availabilityOpen;
    final String maslakName;
    final String boardLabel;
    final String foundedYear;
    final String location;
    final int? yearsOperating;
    final int studentCount;
    final List<({String name, String? nameUr})> madrasaCategories;
    final List<({String name, String? nameUr, String tag})> programmes;
    final String phone;
    final String whatsapp;
    final String aboutText;
    final _PublicAdmissionDetails admission;
    final List<_PublicTeacherItem> teachers;
    final List<ProfileDocumentDto> galleryPhotos;

    final List<
      ({String name, String? nameUr, String displayName, int sortOrder})
    >
    darjaList;
    if (publicData != null) {
      darjaList = publicData!.darjaLevels
          .map(
            (d) => (
              name: d.name,
              nameUr: d.nameUr.isNotEmpty ? d.nameUr : null,
              displayName: d.displayName.isNotEmpty ? d.displayName : d.name,
              sortOrder: d.sortOrder,
            ),
          )
          .toList();
    } else {
      darjaList = availableDarjas
          .map(
            (d) => (
              name: d.name,
              nameUr: d.nameUr.isNotEmpty ? d.nameUr : null,
              displayName: d.displayName.isNotEmpty ? d.displayName : d.name,
              sortOrder: d.sortOrder,
            ),
          )
          .toList();
    }
    darjaList.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final List<_PublicSyllabusItem> syllabusItems;

    if (publicData != null) {
      final d = publicData!;
      publicName = d.publicName;
      urduName = d.publicNameUr.trim().isNotEmpty
          ? d.publicNameUr.trim()
          : _resolveUrduName(d.publicName, d.descriptionUr);
      logoUrl = d.logoUrl;
      identityVerified = d.identityVerified;
      visibilityStatus = d.visibilityStatus;
      availabilityOpen = d.availabilityOpen;
      maslakName = d.maslak?.name ?? '—';
      boardLabel =
          d.boardAffiliation != null && d.boardAffiliation!.trim().isNotEmpty
          ? recognizedBoardDisplayName(recognizedBoards, d.boardAffiliation!)
          : '—';
      foundedYear = d.foundingYear?.toString() ?? '—';
      location = d.location?.displayLocation ?? d.fullAddress ?? '—';
      yearsOperating = d.foundingYear == null
          ? null
          : (DateTime.now().year - d.foundingYear!).clamp(0, 999);
      studentCount = d.studentCount > 0
          ? d.studentCount
          : (analytics?.activeStudentsTotal ?? 0);
      madrasaCategories = d.categories
          .where(
            (c) => const {'boys_only', 'girls_only', 'mixed'}.contains(c.code),
          )
          .map(
            (c) =>
                (name: c.name, nameUr: c.nameUr.isNotEmpty ? c.nameUr : null),
          )
          .toList();
      programmes = d.programmes.isNotEmpty
          ? d.programmes
                .map((p) => (name: p.name, nameUr: p.nameUr, tag: p.tag))
                .toList()
          : d.categories
                .where(
                  (c) => !const {
                    'boys_only',
                    'girls_only',
                    'mixed',
                  }.contains(c.code),
                )
                .map(
                  (c) => (
                    name: c.name,
                    nameUr: c.nameUr.isNotEmpty ? c.nameUr : null,
                    tag: d.institutionType.toLowerCase() == 'hybrid'
                        ? 'Hybrid'
                        : 'Madrasa',
                  ),
                )
                .toList();
      phone = d.contactPhone?.trim() ?? '';
      whatsapp = d.contactWhatsapp?.trim() ?? '';
      aboutText = (d.descriptionUr ?? d.description ?? '').trim();
      admission = _PublicAdmissionDetails.fromRaw(d.admissionCardDetails);
      syllabusItems = d.syllabus
          .map(
            (s) => (
              id: s.id,
              title: s.title,
              track: s.track,
              academicYear: s.academicYear,
              fileName: s.fileName,
              fileUrl: s.fileUrl,
              fileSize: s.fileSize,
            ),
          )
          .toList();
      teachers = d.staff
          .map(
            (s) => _PublicTeacherItem(
              id: s.id,
              displayName: s.displayName,
              displayNameUrdu: s.displayNameUrdu,
              assignedTrack: s.assignedTrack,
              yearsExperience: s.yearsExperience,
              bio: s.bio,
              photoUrl: s.photoUrl,
              subjects: s.subjects.map((subj) => subj.name).toList(),
            ),
          )
          .toList();
      galleryPhotos = const [];
    } else if (profile != null) {
      final p = profile!;
      publicName = p.publicName;
      urduName = TenantInstitutionTitle.resolveUrduInstitutionName(p);
      logoUrl = p.logoUrl;
      identityVerified = p.identityVerified;
      visibilityStatus = p.visibilityStatus;
      availabilityOpen = p.availabilityOpen;
      maslakName = p.maslakName ?? '—';
      boardLabel = p.boardAffiliation.trim().isEmpty
          ? '—'
          : recognizedBoardDisplayName(recognizedBoards, p.boardAffiliation);
      foundedYear = p.foundingYear?.toString() ?? '—';
      location = _locationLabel(p);
      yearsOperating = p.foundingYear == null
          ? null
          : (DateTime.now().year - p.foundingYear!).clamp(0, 999);
      studentCount = analytics?.activeStudentsTotal ?? 0;
      madrasaCategories = p.categories
          .where(
            (c) => const {'boys_only', 'girls_only', 'mixed'}.contains(c.code),
          )
          .map(
            (c) =>
                (name: c.name, nameUr: c.nameUr.isNotEmpty ? c.nameUr : null),
          )
          .toList();
      programmes = p.categories
          .where(
            (c) => !const {'boys_only', 'girls_only', 'mixed'}.contains(c.code),
          )
          .map(
            (c) => (
              name: c.name,
              nameUr: c.nameUr.isNotEmpty ? c.nameUr : null,
              tag: p.institutionType == InstitutionType.hybrid
                  ? 'Hybrid'
                  : 'Madrasa',
            ),
          )
          .toList();
      phone = p.contactPhone.trim();
      whatsapp = p.contactWhatsapp.trim();
      aboutText = p.descriptionUr.trim();
      admission = _PublicAdmissionDetails.fromRaw(p.admissionCardDetails);
      syllabusItems = syllabus
          .map(
            (s) => (
              id: s.id,
              title: s.title,
              track: s.track,
              academicYear: s.academicYear,
              fileName: s.originalFilename,
              fileUrl: s.downloadUrl,
              fileSize: s.fileSizeBytes,
            ),
          )
          .toList();
      teachers = publicStaff
          .map(
            (s) => _PublicTeacherItem(
              id: s.id,
              displayName: s.displayName,
              displayNameUrdu: s.displayNameUrdu,
              assignedTrack: s.assignedTrack,
              yearsExperience: s.yearsExperience,
              qualifications: s.qualifications,
              photoUrl: s.photoUrl,
              subjects: s.assignedSubjectIds
                  .map((id) => subjectNames[id] ?? '')
                  .where((n) => n.isNotEmpty)
                  .toList(),
            ),
          )
          .toList();
      galleryPhotos = p.galleryPhotos;
    } else {
      return const SizedBox.shrink();
    }

    final programmeCount =
        (publicData != null && publicData!.programmeCount > 0)
        ? publicData!.programmeCount
        : programmes.length;
    final schoolClasses =
        publicData?.schoolClasses ?? const <PublicSchoolClassDto>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PublicProfileHero(
          publicName: publicName,
          urduName: urduName,
          logoUrl: logoUrl,
          profile: profile,
          identityVerified: identityVerified,
          visibilityStatus: visibilityStatus,
        ),
        const SizedBox(height: AppSpacing.s4),
        if (availabilityOpen) ...[
          const _OpenToAllMaslaksBanner(),
          const SizedBox(height: AppSpacing.s4),
        ],
        _PublicSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PublicInfoGrid(
                maslak: maslakName,
                board: boardLabel,
                foundedYear: foundedYear,
                location: location,
              ),
              const SizedBox(height: AppSpacing.s4),
              const Divider(color: AppColors.borderDefault, height: 1),
              const SizedBox(height: AppSpacing.s4),
              _PublicStatsGrid(
                programmes: programmeCount > 0 ? '$programmeCount' : '—',
                students: studentCount > 0 ? '$studentCount' : '—',
                years: yearsOperating?.toString() ?? '—',
              ),
            ],
          ),
        ),
        if (_canShowContact) ...[
          const SizedBox(height: AppSpacing.s4),
          _PublicSectionCard(
            child: _PublicContactActions(phone: phone, whatsapp: whatsapp),
          ),
        ],
        if (aboutText.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          _PublicSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _PublicSectionHeader(
                  english: 'About Madrasa',
                  urdu: 'جامعہ کے بارے میں',
                ),
                const SizedBox(height: AppSpacing.s4),
                _PublicAboutText(text: aboutText),
              ],
            ),
          ),
        ],
        if (admission.isOpen) ...[
          const SizedBox(height: AppSpacing.s4),
          _PublicSectionCard(
            child: _PublicAdmissionsContent(details: admission),
          ),
        ],
        if (madrasaCategories.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          _PublicSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _PublicSectionHeader(
                  english: 'Madrasa Categories',
                  urdu: 'مدرسہ کی اقسام',
                ),
                const SizedBox(height: AppSpacing.s3),
                Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s2,
                  children: madrasaCategories
                      .map(
                        (category) => AppStatusBadge(
                          label: category.name,
                          type: BadgeType.info,
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ],
        if (programmes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          _PublicSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _PublicSectionHeader(
                  english: 'Offered Programmes',
                  urdu: 'پیش کردہ پروگرام',
                ),
                const SizedBox(height: AppSpacing.s4),
                ...programmes.map(
                  (prog) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                    child: _PublicProgrammeRow(
                      tag: prog.tag,
                      englishName: prog.name,
                      urduName: prog.nameUr ?? '',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (darjaList.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          _PublicSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _PublicSectionHeader(
                  english: 'Offered Darja Levels (Dars-e-Nizami)',
                  urdu: 'تدریسی درجات (درسِ نظامی)',
                ),
                const SizedBox(height: AppSpacing.s4),
                ...darjaList.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                    child: _PublicDarjaRow(
                      index: entry.key + 1,
                      nameEn: entry.value.name,
                      nameUr: entry.value.nameUr ?? '',
                      displayName: entry.value.displayName,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (schoolClasses.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          _PublicSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _PublicSectionHeader(
                  english: 'School Classes & Sections',
                  urdu: 'اسکول کی جماعتیں اور سیکشنز',
                ),
                const SizedBox(height: AppSpacing.s3),
                ...schoolClasses.map(
                  (schoolClass) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.class_outlined,
                      color: AppColors.primary,
                    ),
                    title: Text(schoolClass.name),
                    subtitle: Text(
                      schoolClass.sections.isEmpty
                          ? 'No sections'
                          : '${schoolClass.sections.length} section${schoolClass.sections.length == 1 ? '' : 's'}: ${schoolClass.sections.join(', ')}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (syllabusItems.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          _PublicSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _PublicSectionHeader(
                  english: 'Syllabus & Curriculum',
                  urdu: 'نصاب و نصابی کتب',
                ),
                const SizedBox(height: AppSpacing.s4),
                ...syllabusItems.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                    child: _PublicSyllabusItemCard(item: item),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (teachers.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          _PublicSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _PublicSectionHeader(
                  english: 'Our Teachers',
                  urdu: 'ہمارے اساتذہ',
                ),
                const SizedBox(height: AppSpacing.s4),
                _PublicTeachersSlider(teachers: teachers),
              ],
            ),
          ),
        ],
        if (galleryPhotos.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          _PublicSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _PublicSectionHeader(
                  english: 'Campus Gallery',
                  urdu: 'کیمپس گیلری',
                ),
                const SizedBox(height: AppSpacing.s4),
                _PublicGalleryGrid(photos: galleryPhotos),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s4),
        _PublicSectionCard(
          child: _PublicEventsSection(
            tenantId: publicData?.tenantId ?? profile?.tenantId ?? '',
          ),
        ),
      ],
    );
  }

  static String _locationLabel(MadrasaProfileDto profile) {
    return '';
  }
}

class _PublicProfileHero extends StatelessWidget {
  const _PublicProfileHero({
    required this.publicName,
    this.urduName,
    this.logoUrl,
    this.profile,
    required this.identityVerified,
    required this.visibilityStatus,
  });

  final String publicName;
  final String? urduName;
  final String? logoUrl;
  final MadrasaProfileDto? profile;
  final bool identityVerified;
  final dynamic visibilityStatus;

  @override
  Widget build(BuildContext context) {
    final effectiveLogo = logoUrl ?? profile?.logoUrl;
    final hasLogo = effectiveLogo != null && effectiveLogo.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        AppSpacing.s6,
        AppSpacing.s4,
        AppSpacing.s5,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE8F5F0), AppColors.surfaceCanvas],
        ),
        border: Border(bottom: BorderSide(color: AppColors.borderDefault)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: profile != null
                ? TenantInstitutionAvatar(
                    profile: profile,
                    size: 112,
                    iconSize: 50,
                  )
                : Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primarySubtle,
                      border: Border.all(
                        color: AppColors.primarySubtleBorder,
                        width: 2,
                      ),
                      image: hasLogo
                          ? DecorationImage(
                              image: NetworkImage(effectiveLogo),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: hasLogo
                        ? null
                        : const Icon(
                            Icons.mosque_outlined,
                            color: AppColors.primary,
                            size: 50,
                          ),
                  ),
          ),
          const SizedBox(height: AppSpacing.s4),
          BilingualLabel(
            english: publicName,
            urdu: urduName,
            englishStyle: AppTypography.display.copyWith(
              fontSize: 30,
              height: 38 / 30,
              color: AppColors.textPrimary,
            ),
            urduStyle: AppTypography.urduHeading.copyWith(
              color: AppColors.primary,
              fontSize: 22,
              height: 32 / 22,
            ),
            maxEnglishLines: 3,
            maxUrduLines: 2,
          ),
          const SizedBox(height: AppSpacing.s4),
          Center(
            child: _PublicStatusRow(
              identityVerified: identityVerified,
              visibilityStatus: visibilityStatus,
            ),
          ),
        ],
      ),
    );
  }
}

class _OpenToAllMaslaksBanner extends StatelessWidget {
  const _OpenToAllMaslaksBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primarySubtleBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.diversity_3_outlined,
              color: AppColors.textInverse,
              size: 23,
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: BilingualLabel(
              english: 'Open to all maslaks',
              urdu: 'تمام مسالک کے لیے کھلا ہے',
              englishStyle: AppTypography.h6.copyWith(
                color: AppColors.primaryPressed,
              ),
              urduStyle: AppTypography.urduBody.copyWith(
                color: AppColors.primary,
              ),
              maxEnglishLines: 1,
              maxUrduLines: 2,
            ),
          ),
          const Icon(Icons.verified_rounded, color: AppColors.primary),
        ],
      ),
    );
  }
}

class _PublicStatusRow extends StatelessWidget {
  const _PublicStatusRow({
    required this.identityVerified,
    required this.visibilityStatus,
  });

  final bool identityVerified;
  final dynamic visibilityStatus;

  @override
  Widget build(BuildContext context) {
    final String statusLabel;
    final BadgeType badgeType;

    if (visibilityStatus is ProfileVisibility) {
      final vis = visibilityStatus as ProfileVisibility;
      statusLabel = switch (vis) {
        ProfileVisibility.listed => 'Listed',
        ProfileVisibility.underReview => 'Under review',
        ProfileVisibility.suspended => 'Suspended',
        ProfileVisibility.unlisted => 'Unlisted',
      };
      badgeType = switch (vis) {
        ProfileVisibility.listed => BadgeType.success,
        ProfileVisibility.underReview => BadgeType.warning,
        ProfileVisibility.suspended => BadgeType.error,
        ProfileVisibility.unlisted => BadgeType.inactive,
      };
    } else {
      final str = (visibilityStatus?.toString() ?? 'listed').toLowerCase();
      statusLabel = switch (str) {
        'listed' => 'Listed',
        'under_review' => 'Under review',
        'suspended' => 'Suspended',
        'unlisted' => 'Unlisted',
        _ => 'Listed',
      };
      badgeType = switch (str) {
        'listed' => BadgeType.success,
        'under_review' => BadgeType.warning,
        'suspended' => BadgeType.error,
        'unlisted' => BadgeType.inactive,
        _ => BadgeType.success,
      };
    }

    return Wrap(
      spacing: AppSpacing.s2,
      runSpacing: AppSpacing.s2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (identityVerified) const AppVerifiedBadge(size: 22),
        AppStatusBadge(label: statusLabel, type: badgeType),
      ],
    );
  }
}

class _PublicInfoGrid extends StatelessWidget {
  const _PublicInfoGrid({
    required this.maslak,
    required this.board,
    required this.foundedYear,
    required this.location,
  });

  final String maslak;
  final String board;
  final String foundedYear;
  final String location;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = AppSpacing.s3;
        final cellWidth = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            SizedBox(
              width: cellWidth,
              child: _PublicInfoTile(
                icon: Icons.account_circle_outlined,
                labelEn: 'Maslak',
                labelUr: 'مسلک',
                value: maslak,
              ),
            ),
            SizedBox(
              width: cellWidth,
              child: _PublicInfoTile(
                icon: Icons.shield_outlined,
                labelEn: 'Board',
                labelUr: 'بورڈ',
                value: board,
              ),
            ),
            SizedBox(
              width: cellWidth,
              child: _PublicInfoTile(
                icon: Icons.calendar_today_outlined,
                labelEn: 'Founded',
                labelUr: 'قیام',
                value: foundedYear,
              ),
            ),
            SizedBox(
              width: cellWidth,
              child: _PublicInfoTile(
                icon: Icons.location_on_outlined,
                labelEn: 'Location',
                labelUr: 'مقام',
                value: location,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PublicInfoTile extends StatelessWidget {
  const _PublicInfoTile({
    required this.icon,
    required this.labelEn,
    required this.labelUr,
    required this.value,
  });

  final IconData icon;
  final String labelEn;
  final String labelUr;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primarySubtleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(height: AppSpacing.s2),
          BilingualLabel(
            english: labelEn,
            urdu: labelUr,
            englishStyle: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
            urduStyle: AppTypography.urduLabel.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            value,
            style: AppTypography.h5.copyWith(color: AppColors.textPrimary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _PublicContactActions extends StatelessWidget {
  const _PublicContactActions({required this.phone, required this.whatsapp});

  final String phone;
  final String whatsapp;

  Future<void> _launchTel(String value) async {
    final uri = Uri(scheme: 'tel', path: value.replaceAll(RegExp(r'\s'), ''));
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _launchWhatsApp(String value) async {
    final digits = value.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.parse('https://wa.me/$digits');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPhone = phone.trim().isNotEmpty;
    final hasWhatsapp = whatsapp.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasPhone)
          AppPrimaryButton(
            label: 'Contact Now',
            urduLabel: 'رابطہ کریں',
            icon: const Icon(Icons.phone_outlined, size: 20),
            onPressed: () => _launchTel(phone),
          ),
        if (hasPhone && hasWhatsapp) const SizedBox(height: AppSpacing.s3),
        if (hasWhatsapp)
          SizedBox(
            height: AppDimensions.buttonHeightSmall,
            child: OutlinedButton.icon(
              onPressed: () => _launchWhatsApp(whatsapp),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primarySubtleBorder),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
              ),
              icon: const Icon(Icons.chat_outlined, size: 18),
              label: const Text('WhatsApp'),
            ),
          ),
      ],
    );
  }
}

class _PublicStatsGrid extends StatelessWidget {
  const _PublicStatsGrid({
    required this.programmes,
    required this.students,
    required this.years,
  });

  final String programmes;
  final String students;
  final String years;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = AppSpacing.s3;
        final cellWidth = (constraints.maxWidth - (gap * 2)) / 3;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            SizedBox(
              width: cellWidth,
              child: _PublicMetricCard(
                icon: Icons.menu_book_rounded,
                value: programmes,
                labelEn: 'Programmes',
                accent: AppColors.primary,
              ),
            ),
            SizedBox(
              width: cellWidth,
              child: _PublicMetricCard(
                icon: Icons.groups_rounded,
                value: students,
                labelEn: 'Students',
                accent: AppColors.info,
              ),
            ),
            SizedBox(
              width: cellWidth,
              child: _PublicMetricCard(
                icon: Icons.history_rounded,
                value: years,
                labelEn: 'Years',
                accent: AppColors.accentPressed,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PublicMetricCard extends StatelessWidget {
  const _PublicMetricCard({
    required this.icon,
    required this.value,
    required this.labelEn,
    required this.accent,
  });

  final IconData icon;
  final String value;
  final String labelEn;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s2,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A161B1A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.12),
              border: Border.all(color: accent.withValues(alpha: 0.28)),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            value,
            style: AppTypography.h2.copyWith(
              color: AppColors.textPrimary,
              fontSize: 22,
              height: 1.1,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            labelEn,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PublicAboutText extends StatefulWidget {
  const _PublicAboutText({required this.text});

  final String text;

  @override
  State<_PublicAboutText> createState() => _PublicAboutTextState();
}

class _PublicAboutTextState extends State<_PublicAboutText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.text,
          style: AppTypography.urduBody.copyWith(color: AppColors.textPrimary),
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          maxLines: _expanded ? null : 4,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.s2),
        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Text(
              _expanded ? 'Read Less' : 'Read More...',
              style: AppTypography.body.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PublicAdmissionDetails {
  const _PublicAdmissionDetails({
    this.isOpen = false,
    this.lastDate,
    this.entryTestDate,
    this.requiredDocuments = const [],
  });

  final bool isOpen;
  final DateTime? lastDate;
  final DateTime? entryTestDate;
  final List<String> requiredDocuments;

  static _PublicAdmissionDetails fromRaw(String? raw) {
    throw UnimplementedError();
  }
}

class _PublicAdmissionsContent extends StatelessWidget {
  const _PublicAdmissionsContent({required this.details});

  final _PublicAdmissionDetails details;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PublicSectionHeader(
          english: 'Admissions Open',
          urdu: 'داخلے کھلے ہیں',
          trailing: AppStatusBadge(label: 'OPEN', type: BadgeType.success),
        ),
        const SizedBox(height: AppSpacing.s4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.s4),
          decoration: BoxDecoration(
            color: AppColors.primarySubtle,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: AppColors.primarySubtleBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (details.lastDate != null || details.entryTestDate != null)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final hasBoth =
                        details.lastDate != null &&
                        details.entryTestDate != null;
                    final gap = AppSpacing.s3;
                    final cellWidth = hasBoth
                        ? (constraints.maxWidth - gap) / 2
                        : constraints.maxWidth;

                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        if (details.lastDate != null)
                          SizedBox(
                            width: cellWidth,
                            child: _AdmissionDateTile(
                              labelEn: 'End Date',
                              labelUr: 'آخری تاریخ',
                              date: details.lastDate!,
                              highlight: true,
                            ),
                          ),
                        if (details.entryTestDate != null)
                          SizedBox(
                            width: cellWidth,
                            child: _AdmissionDateTile(
                              labelEn: 'Entry Test Date',
                              labelUr: 'انٹری ٹیسٹ کی تاریخ',
                              date: details.entryTestDate!,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              if (details.requiredDocuments.isNotEmpty) ...[
                if (details.lastDate != null || details.entryTestDate != null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.s4),
                    child: Divider(
                      color: AppColors.primarySubtleBorder,
                      height: 1,
                    ),
                  ),
                BilingualLabel(
                  english: 'Required Documents',
                  urdu: 'مطلوبہ دستاویزات',
                  englishStyle: AppTypography.h6.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  urduStyle: AppTypography.urduBody.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s2,
                  children: details.requiredDocuments
                      .map((doc) => _AdmissionDocumentChip(label: doc))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AdmissionDateTile extends StatelessWidget {
  const _AdmissionDateTile({
    required this.labelEn,
    required this.labelUr,
    required this.date,
    this.highlight = false,
  });

  final String labelEn;
  final String labelUr;
  final DateTime date;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BilingualLabel(
            english: labelEn,
            urdu: labelUr,
            englishStyle: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            urduStyle: AppTypography.urduLabel.copyWith(
              color: AppColors.textSecondary,
            ),
            gap: AppSpacing.s1,
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            AppDateFormatter.formatDate(date),
            style: AppTypography.h5.copyWith(
              color: highlight ? AppColors.error : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdmissionDocumentChip extends StatelessWidget {
  const _AdmissionDocumentChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 16,
            color: AppColors.accent,
          ),
          const SizedBox(width: AppSpacing.s2),
          Flexible(
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PublicProgrammeRow extends StatelessWidget {
  const _PublicProgrammeRow({
    required this.tag,
    required this.englishName,
    required this.urduName,
  });

  final String tag;
  final String englishName;
  final String urduName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primarySubtleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s2,
                vertical: AppSpacing.s1,
              ),
              decoration: BoxDecoration(
                color: AppColors.infoSubtle,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                tag,
                style: AppTypography.caption.copyWith(
                  color: AppColors.info,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          BilingualLabel(
            english: englishName,
            urdu: urduName,
            englishStyle: AppTypography.h5.copyWith(
              color: AppColors.textPrimary,
            ),
            urduStyle: AppTypography.urduHeading.copyWith(
              color: AppColors.primary,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _PublicDarjaRow extends StatelessWidget {
  const _PublicDarjaRow({
    required this.index,
    required this.nameEn,
    required this.nameUr,
    required this.displayName,
  });

  final int index;
  final String nameEn;
  final String nameUr;
  final String displayName;

  @override
  Widget build(BuildContext context) {
    final effectiveEn = displayName.isNotEmpty ? displayName : nameEn;
    final urduDisplay = nameUr.isNotEmpty ? nameUr : null;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primarySubtleBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primarySubtleBorder,
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(
                '$index',
                style: AppTypography.h6.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(
              effectiveEn,
              style: AppTypography.h5.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (urduDisplay != null) ...[
            const SizedBox(width: AppSpacing.s3),
            Flexible(
              child: Text(
                urduDisplay,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: AppTypography.urduHeading.copyWith(
                  color: AppColors.primary,
                  fontSize: 18,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

typedef _PublicSyllabusItem = ({
  String id,
  String title,
  String track,
  String academicYear,
  String? fileName,
  String? fileUrl,
  int? fileSize,
});

class _PublicSyllabusItemCard extends ConsumerWidget {
  const _PublicSyllabusItemCard({required this.item});

  final _PublicSyllabusItem item;

  String _formatFileSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _openFile(
    BuildContext context,
    WidgetRef ref, {
    required bool isDownload,
  }) async {}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDars = item.track.toLowerCase() != 'school';
    final trackStr = isDars ? 'Dars-e-Nizami' : 'School Track';
    final trackUr = isDars ? 'درسِ نظامی' : 'اسکول سسٹم';
    final trackColor = isDars ? AppColors.primary : const Color(0xFF1E6091);
    final sizeLabel = _formatFileSize(item.fileSize);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primarySubtleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: trackColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: trackColor.withValues(alpha: 0.25)),
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  color: trackColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      item.title,
                      style: AppTypography.h5.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s1),
                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s1,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s2,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: trackColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: trackColor.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            '$trackStr ($trackUr)',
                            style: AppTypography.caption.copyWith(
                              color: trackColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        if (item.academicYear.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s2,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSunken,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: Border.all(
                                color: AppColors.borderDefault,
                              ),
                            ),
                            child: Text(
                              item.academicYear,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                                fontSize: 11,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s3,
              vertical: AppSpacing.s2,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.description_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Text(
                    item.fileName ??
                        (item.fileUrl != null &&
                                item.fileUrl!.split('/').last.isNotEmpty
                            ? item.fileUrl!.split('/').last
                            : 'Curriculum Document'),
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (sizeLabel.isNotEmpty) ...[
                  const SizedBox(width: AppSpacing.s2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceDefault,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: AppColors.borderDefault),
                    ),
                    child: Text(
                      sizeLabel,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.s3),
          const Divider(color: AppColors.borderDefault, height: 1),
          const SizedBox(height: AppSpacing.s3),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openFile(context, ref, isDownload: false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: AppSpacing.s2,
                    ),
                    minimumSize: const Size(0, 36),
                  ),
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('View'),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _openFile(context, ref, isDownload: true),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textInverse,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: AppSpacing.s2,
                    ),
                    minimumSize: const Size(0, 36),
                  ),
                  icon: const Icon(Icons.download_rounded, size: 16),
                  label: const Text('Download'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PublicSyllabusPdfViewerDialog extends StatelessWidget {
  const _PublicSyllabusPdfViewerDialog({
    required this.item,
    required this.resolvedUrl,
    this.apiClient,
  });

  final _PublicSyllabusItem item;
  final String resolvedUrl;
  final ApiClient? apiClient;

  Future<Uint8List> _fetchBytes() async {
    throw UnimplementedError();
  }

  @override
  Widget build(BuildContext context) {
    final isDars = item.track.toLowerCase() != 'school';
    final trackStr = isDars ? 'Dars-e-Nizami' : 'School Track';

    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: 'Close / بند کریں',
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${item.academicYear} • $trackStr',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.download_rounded),
              tooltip: 'Download file / فائل ڈاؤنلوڈ کریں',
              onPressed: () async {
                final uri = Uri.tryParse(resolvedUrl);
                if (uri != null) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
            ),
          ],
        ),
        body: PdfPreview(
          canChangeOrientation: false,
          canChangePageFormat: false,
          canDebug: false,
          allowPrinting: true,
          allowSharing: true,
          pdfFileName: item.fileName ?? '${item.title}.pdf',
          loadingWidget: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: AppColors.primary),
                SizedBox(height: AppSpacing.s3),
                Text(
                  'Loading document / دستاویز لوڈ ہو رہی ہے...',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          onError: (context, error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.error,
                    size: 48,
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  const Text(
                    'Could not load document preview / دستاویز کا پیش منظر لوڈ نہیں ہو سکا',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  FilledButton.icon(
                    onPressed: () async {
                      final uri = Uri.tryParse(resolvedUrl);
                      if (uri != null) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                    icon: const Icon(Icons.open_in_browser_rounded),
                    label: const Text('Open externally'),
                  ),
                ],
              ),
            ),
          ),
          build: (_) => _fetchBytes(),
        ),
      ),
    );
  }
}

class _PublicSyllabusImageViewerDialog extends StatelessWidget {
  const _PublicSyllabusImageViewerDialog({
    required this.title,
    this.fileName,
    required this.imageUrl,
  });

  final String title;
  final String? fileName;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: AppColors.textPrimary,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: 'Close / بند کریں',
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            fileName ?? title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.download_rounded),
              tooltip: 'Download / ڈاؤنلوڈ',
              onPressed: () async {
                final uri = Uri.tryParse(imageUrl);
                if (uri != null) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
            ),
          ],
        ),
        body: Center(
          child: InteractiveViewer(
            minScale: 1.0,
            maxScale: 5.0,
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.broken_image_rounded,
                          color: Colors.white70,
                          size: 48,
                        ),
                        const SizedBox(height: AppSpacing.s3),
                        const Text(
                          'Could not load image / تصویر لوڈ نہیں ہو سکی',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: AppSpacing.s3),
                        FilledButton.icon(
                          onPressed: () async {
                            final uri = Uri.tryParse(imageUrl);
                            if (uri != null) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          },
                          icon: const Icon(Icons.open_in_browser_rounded),
                          label: const Text('Open externally'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PublicTeacherItem {
  const _PublicTeacherItem({
    required this.id,
    required this.displayName,
    this.displayNameUrdu,
    required this.assignedTrack,
    this.yearsExperience = 0,
    this.qualifications,
    this.photoUrl,
    this.bio = '',
    this.subjects = const [],
  });

  final String id;
  final String displayName;
  final String? displayNameUrdu;
  final String assignedTrack;
  final int yearsExperience;
  final String? qualifications;
  final String? photoUrl;
  final String bio;
  final List<String> subjects;
}

class _PublicTeachersSlider extends StatefulWidget {
  const _PublicTeachersSlider({required this.teachers});

  final List<_PublicTeacherItem> teachers;

  @override
  State<_PublicTeachersSlider> createState() => _PublicTeachersSliderState();
}

class _PublicTeachersSliderState extends State<_PublicTeachersSlider> {
  static const double _cardHeight = 380;
  static const double _viewportFraction = 0.96;

  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: _viewportFraction);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.teachers.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: _cardHeight,
          child: PageView.builder(
            controller: _pageController,
            padEnds: false,
            itemCount: widget.teachers.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              final isLast = index == widget.teachers.length - 1;
              return Padding(
                padding: EdgeInsets.only(right: isLast ? 0 : AppSpacing.s3),
                child: _PublicTeacherCard(teacher: widget.teachers[index]),
              );
            },
          ),
        ),
        if (widget.teachers.length > 1) ...[
          const SizedBox(height: AppSpacing.s3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.teachers.length, (index) {
              final active = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s1),
                width: active ? 18 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : AppColors.borderDefault,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _PublicTeacherCard extends StatelessWidget {
  const _PublicTeacherCard({required this.teacher});

  final _PublicTeacherItem teacher;

  @override
  Widget build(BuildContext context) {
    final urduName = teacher.displayNameUrdu?.trim() ?? '';
    final experience = teacher.yearsExperience > 0
        ? '${teacher.yearsExperience} years'
        : null;
    final qualifications = teacher.qualifications?.trim().isNotEmpty == true
        ? teacher.qualifications!.trim()
        : (teacher.bio.trim().isNotEmpty ? teacher.bio.trim() : null);
    final trackLabel = teacher.assignedTrack.isEmpty
        ? 'Teaching staff'
        : '${teacher.assignedTrack[0].toUpperCase()}${teacher.assignedTrack.substring(1)} track';

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderStrong, width: 1.5),
        boxShadow: AppElevation.floatingCard,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 108,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primarySubtle, Color(0xFFF4F8F6)],
              ),
            ),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceDefault,
                  border: Border.all(color: AppColors.borderStrong),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14161B1A),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.primarySubtle,
                  backgroundImage:
                      teacher.photoUrl != null && teacher.photoUrl!.isNotEmpty
                      ? NetworkImage(teacher.photoUrl!)
                      : null,
                  child: teacher.photoUrl == null || teacher.photoUrl!.isEmpty
                      ? Text(
                          teacher.displayName.isNotEmpty
                              ? teacher.displayName[0].toUpperCase()
                              : '?',
                          style: AppTypography.h3.copyWith(
                            color: AppColors.primary,
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BilingualLabel(
                  english: teacher.displayName,
                  urdu: urduName.isNotEmpty ? urduName : null,
                  englishStyle: AppTypography.h5.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  urduStyle: AppTypography.urduHeading.copyWith(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  maxEnglishLines: 1,
                  maxUrduLines: 1,
                  gap: AppSpacing.s3,
                ),
                const SizedBox(height: AppSpacing.s2),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: AppSpacing.s1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: AppColors.primarySubtleBorder),
                    ),
                    child: Text(
                      trackLabel,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                const Divider(color: AppColors.borderDefault, height: 1),
                const SizedBox(height: AppSpacing.s3),
                if (teacher.subjects.isNotEmpty)
                  _TeacherDetailRow(
                    icon: Icons.menu_book_outlined,
                    labelEn: 'Subjects',
                    labelUr: 'مضامین',
                    value: teacher.subjects.join(', '),
                  ),
                if (experience != null) ...[
                  if (teacher.subjects.isNotEmpty)
                    const SizedBox(height: AppSpacing.s3),
                  _TeacherDetailRow(
                    icon: Icons.workspace_premium_outlined,
                    labelEn: 'Experience',
                    labelUr: 'تجربہ',
                    value: experience,
                  ),
                ],
                if (qualifications != null && qualifications.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s3),
                  _TeacherDetailRow(
                    icon: Icons.school_outlined,
                    labelEn: 'Qualifications',
                    labelUr: 'قابلیت',
                    value: qualifications,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeacherDetailRow extends StatelessWidget {
  const _TeacherDetailRow({
    required this.icon,
    required this.labelEn,
    required this.labelUr,
    required this.value,
  });

  final IconData icon;
  final String labelEn;
  final String labelUr;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primarySubtle,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BilingualLabel(
                english: labelEn,
                urdu: labelUr,
                englishStyle: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                urduStyle: AppTypography.urduLabel.copyWith(
                  color: AppColors.textSecondary,
                ),
                gap: AppSpacing.s1,
                maxEnglishLines: 1,
                maxUrduLines: 1,
              ),
              const SizedBox(height: AppSpacing.s1),
              Text(
                value,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PublicGalleryGrid extends StatelessWidget {
  const _PublicGalleryGrid({required this.photos});

  final List<ProfileDocumentDto> photos;

  @override
  Widget build(BuildContext context) {
    final visible = photos.take(3).toList();
    final remaining = photos.length - visible.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = AppSpacing.s3;
        final cell = (constraints.maxWidth - gap) / 2;
        final cells = <Widget>[
          for (var index = 0; index < visible.length; index++)
            _GalleryCell(
              photo: visible[index],
              size: cell,
              onTap: () => _openGallery(context, index),
            ),
          if (remaining > 0)
            _GalleryMoreCell(
              count: remaining,
              size: cell,
              onTap: () => _openGallery(context, visible.length),
            ),
        ];

        return Wrap(spacing: gap, runSpacing: gap, children: cells);
      },
    );
  }

  void _openGallery(BuildContext context, int initialIndex) {
    Future<dynamic>.value(null);
  }
}

class _GalleryCell extends StatelessWidget {
  const _GalleryCell({
    required this.photo,
    required this.size,
    required this.onTap,
  });

  final ProfileDocumentDto photo;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySubtle,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: size,
          height:
              size +
              (MediaQuery.textScalerOf(context).scale(12) - 12).clamp(0, 24),
          child: photo.downloadUrl != null && photo.downloadUrl!.isNotEmpty
              ? Image.network(
                  photo.downloadUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _GalleryPlaceholder(),
                )
              : const _GalleryPlaceholder(),
        ),
      ),
    );
  }
}

class _GalleryMoreCell extends StatelessWidget {
  const _GalleryMoreCell({
    required this.count,
    required this.size,
    required this.onTap,
  });

  final int count;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: size,
          height:
              size +
              (MediaQuery.textScalerOf(context).scale(12) - 12).clamp(0, 24),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.primarySubtleBorder),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '+$count',
                style: AppTypography.h3.copyWith(color: AppColors.textPrimary),
              ),
              Text(
                'View More',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GalleryLightbox extends StatefulWidget {
  const _GalleryLightbox({required this.photos, required this.initialIndex});

  final List<ProfileDocumentDto> photos;
  final int initialIndex;

  @override
  State<_GalleryLightbox> createState() => _GalleryLightboxState();
}

class _GalleryLightboxState extends State<_GalleryLightbox> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _move(int delta) {}

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: AppColors.textPrimary,
      child: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: widget.photos.length,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (_, index) {
                final url = widget.photos[index].downloadUrl;
                if (url == null || url.isEmpty) {
                  return const _GalleryPlaceholder();
                }
                return InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Center(
                    child: Image.network(
                      url,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) =>
                          progress == null
                          ? child
                          : const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.textInverse,
                              ),
                            ),
                      errorBuilder: (_, _, _) => const _GalleryPlaceholder(),
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: AppSpacing.s3,
              left: AppSpacing.s3,
              right: AppSpacing.s3,
              child: Row(
                children: [
                  IconButton.filled(
                    tooltip: 'Close gallery',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: AppSpacing.s2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.overlay,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '${_index + 1} / ${widget.photos.length}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textInverse,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_index > 0)
              Positioned(
                left: AppSpacing.s3,
                top: 0,
                bottom: 0,
                child: Center(
                  child: IconButton.filled(
                    tooltip: 'Previous photo',
                    onPressed: () => _move(-1),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                ),
              ),
            if (_index < widget.photos.length - 1)
              Positioned(
                right: AppSpacing.s3,
                top: 0,
                bottom: 0,
                child: Center(
                  child: IconButton.filled(
                    tooltip: 'Next photo',
                    onPressed: () => _move(1),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GalleryPlaceholder extends StatelessWidget {
  const _GalleryPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.primarySubtle,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          color: AppColors.textTertiary,
          size: 32,
        ),
      ),
    );
  }
}

class _PublicEventsSection extends ConsumerWidget {
  const _PublicEventsSection({required this.tenantId});

  final String tenantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(
      publicEventListProvider(PublicEventFilter(tenantId)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PublicSectionHeader(
          english: 'Events & Announcements',
          urdu: 'تقاریب اور اعلانات',
        ),
        const SizedBox(height: AppSpacing.s3),
        events.when(
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => Text(
            'Events could not be loaded.',
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          data: (page) => page.items.isEmpty
              ? Text(
                  'No public events or announcements at this time.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                )
              : Column(
                  children: page.items
                      .take(3)
                      .map(
                        (event) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            child: Icon(Icons.event_outlined),
                          ),
                          title: Text(event.title),
                          subtitle: Text(
                            AppDateFormatter.formatDate(event.eventDate),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () =>
                              context.push(Routes.publicEvent(event.id)),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}
