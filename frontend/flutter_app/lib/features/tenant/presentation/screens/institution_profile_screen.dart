import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/utils/short_identifier.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/utils/board_name.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../providers/app_providers.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../auth/data/models/auth_dto.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../data/models/madrasa_profile_dto.dart';
import '../providers/tenant_notifier.dart';
import '../widgets/tenant_institution_avatar.dart';
import '../widgets/tenant_layout.dart';

class InstitutionProfileScreen extends ConsumerWidget {
  const InstitutionProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(tenantProfileProvider);
    final boardsAsync = ref.watch(boardReferenceProvider);
    final syllabusAsync = ref.watch(tenantSyllabusProvider);
    final rbac = ref.watch(rbacProvider);
    final auth = ref.watch(authStateProvider).asData?.value;
    final accountUser = auth is Authenticated ? auth.user : null;

    Future<void> refresh() async {
      ref.invalidate(tenantProfileProvider);
      ref.invalidate(boardReferenceProvider);
      ref.invalidate(tenantSyllabusProvider);
      await ref.read(tenantProfileProvider.future);
    }

    return profileAsync.when(
      loading: () => const _ProfileViewSkeleton(),
      error: (error, _) => AppErrorState(
        title: 'پروفائل لوڈ نہیں ہو سکا',
        subtitle: 'براہِ کرم دوبارہ کوشش کریں۔',
        onRetry: refresh,
      ),
      data: (profile) {
        if (profile == null) {
          return AppErrorState(
            title: 'پروفائل دستیاب نہیں',
            subtitle: 'ادارے کا پروفائل ابھی دستیاب نہیں ہے۔',
            onRetry: refresh,
          );
        }
        final boards = boardsAsync.asData?.value ?? const [];
        final boardName = recognizedBoardDisplayName(
          boards,
          profile.boardAffiliation,
        );
        final syllabus = syllabusAsync.asData?.value ?? const [];
        final canEdit =
            rbac.isOwnerAdmin &&
            !rbac.isTenantWriteLocked &&
            !profile.isTenantWriteLocked;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TenantSubpageHeader(
              fallbackRoute: Routes.tenantDashboard,
              titleEn: 'Institution Profile',
              titleUr: 'ادارے کا پروفائل',
            ),
            Expanded(
              child: TenantScrollBody(
                onRefresh: refresh,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s4,
                  AppSpacing.s4,
                  AppSpacing.s4,
                  AppSpacing.s8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProfileHero(
                      profile: profile,
                      canEdit: canEdit,
                      onEdit: () => context.go(Routes.tenantProfileEdit),
                      onPublicView: () => context.go(
                        Routes.publicInstitutionProfile(profile.tenantId),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s5),
                    if (accountUser != null) ...[
                      _AccountAccessSection(user: accountUser),
                      const SizedBox(height: AppSpacing.s4),
                    ],
                    _ProfileSection(
                      icon: Icons.info_outline_rounded,
                      titleEn: 'Basic Information',
                      titleUr: 'بنیادی معلومات',
                      children: [
                        _DetailGrid(
                          items: [
                            _DetailData(
                              'Institution Name',
                              'ادارے کا نام',
                              profile.publicName,
                            ),
                            _DetailData(
                              'Founding Year',
                              'قیام کا سال',
                              profile.foundingYear?.toString() ?? 'Not set',
                            ),
                            _DetailData(
                              'Institution Type',
                              'ادارے کی قسم',
                              _institutionType(profile.institutionType),
                            ),
                            _DetailData(
                              'Profile Visibility',
                              'پروفائل کی نمائش',
                              profile.isListed ? 'Listed' : 'Unlisted',
                            ),
                            _DetailData(
                              'Admissions',
                              'داخلے',
                              profile.availabilityOpen ? 'Open' : 'Closed',
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    _ProfileSection(
                      icon: Icons.category_outlined,
                      titleEn: 'Classification',
                      titleUr: 'درجہ بندی',
                      children: [
                        _DetailGrid(
                          items: [
                            _DetailData(
                              'Maslak',
                              'مسلک',
                              _value(profile.maslakName),
                            ),
                            _DetailData(
                              'Board / Wafaq',
                              'بورڈ / وفاق',
                              _value(boardName),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        const _SmallLabel(
                          english: 'Madrasa Categories',
                          urdu: 'مدرسہ کی اقسام',
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        if (profile.categories.isEmpty)
                          const Text('Not set')
                        else
                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: profile.categories
                                .map(
                                  (category) => Chip(
                                    avatar: const Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 16,
                                      color: AppColors.primary,
                                    ),
                                    label: Text(
                                      category.nameUr.trim().isEmpty
                                          ? category.name
                                          : '${category.name} · ${category.nameUr}',
                                    ),
                                    backgroundColor: AppColors.primarySubtle,
                                    side: const BorderSide(
                                      color: AppColors.primarySubtleBorder,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    _ProfileSection(
                      icon: Icons.location_on_outlined,
                      titleEn: 'Location & Contact',
                      titleUr: 'مقام اور رابطہ',
                      children: [
                        _DetailGrid(
                          items: [
                            _DetailData(
                              'City',
                              'شہر',
                              _value(profile.location?.city),
                            ),
                            _DetailData(
                              'Province',
                              'صوبہ',
                              _value(profile.location?.province),
                            ),
                            _DetailData(
                              'Full Address',
                              'مکمل پتہ',
                              _value(profile.fullAddress),
                              wide: true,
                            ),
                            _DetailData(
                              'Contact Phone',
                              'رابطہ نمبر',
                              _value(profile.contactPhone),
                            ),
                            _DetailData(
                              'WhatsApp',
                              'واٹس ایپ',
                              _value(profile.contactWhatsapp),
                            ),
                            _DetailData(
                              'Official Email',
                              'سرکاری ای میل',
                              _value(profile.contactEmail),
                            ),
                            _DetailData(
                              'Head / Muhtamim',
                              'سربراہ / مہتمم',
                              _value(profile.headName),
                            ),
                            _DetailData(
                              'Head Phone',
                              'سربراہ کا فون',
                              _value(profile.headPhone),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    _ProfileSection(
                      icon: Icons.menu_book_outlined,
                      titleEn: 'About Institution',
                      titleUr: 'ادارے کا تعارف',
                      children: [
                        _DescriptionBlock(
                          label: 'English Description',
                          value: profile.description,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        _DescriptionBlock(
                          label: 'اردو تعارف',
                          value: profile.descriptionUr,
                          rtl: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    _AdmissionsSection(raw: profile.admissionCardDetails),
                    const SizedBox(height: AppSpacing.s4),
                    _FilesSection(
                      documents: profile.registrationDocuments,
                      gallery: profile.galleryPhotos,
                      syllabus: syllabus,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    _ProfileSection(
                      icon: Icons.verified_user_outlined,
                      titleEn: 'Verification & Record',
                      titleUr: 'تصدیق اور ریکارڈ',
                      children: [
                        _DetailGrid(
                          items: [
                            _DetailData(
                              'Identity Verification',
                              'شناختی تصدیق',
                              profile.identityVerified
                                  ? 'Verified'
                                  : 'Not verified',
                            ),
                            _DetailData(
                              'Tenant Status',
                              'ادارے کی حیثیت',
                              profile.tenantStatus.value,
                            ),
                            _DetailData(
                              'Created',
                              'تخلیق کی تاریخ',
                              _date(profile.createdAt),
                            ),
                            _DetailData(
                              'Last Updated',
                              'آخری ترمیم',
                              _date(profile.updatedAt),
                            ),
                          ],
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
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.profile,
    required this.canEdit,
    required this.onEdit,
    required this.onPublicView,
  });

  final MadrasaProfileDto profile;
  final bool canEdit;
  final VoidCallback onEdit;
  final VoidCallback onPublicView;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      floating: true,
      padding: EdgeInsets.zero,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s6),
        decoration: BoxDecoration(
          color: AppColors.primarySubtle,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                constraints.maxWidth < 620 ||
                MediaQuery.textScalerOf(context).scale(16) > 22;
            final identity = Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TenantInstitutionAvatar(profile: profile, size: 88),
                const SizedBox(width: AppSpacing.s4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.publicName, style: AppTypography.h3),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        [
                          _institutionType(profile.institutionType),
                          _locationSummary(profile.location),
                        ].where((part) => part.isNotEmpty).join(' · '),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      Wrap(
                        spacing: AppSpacing.s2,
                        runSpacing: AppSpacing.s2,
                        children: [
                          AppStatusBadge(
                            label: profile.identityVerified
                                ? 'Identity Verified'
                                : 'Verification Pending',
                            type: profile.identityVerified
                                ? BadgeType.success
                                : BadgeType.warning,
                          ),
                          AppStatusBadge(
                            label: profile.isListed ? 'Listed' : 'Unlisted',
                            type: profile.isListed
                                ? BadgeType.info
                                : BadgeType.inactive,
                          ),
                          AppStatusBadge(
                            label: profile.availabilityOpen
                                ? 'Admissions Open'
                                : 'Admissions Closed',
                            type: profile.availabilityOpen
                                ? BadgeType.success
                                : BadgeType.inactive,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
            final actions = Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: [
                AppSecondaryButton(
                  label: 'Public Profile',
                  urduLabel: 'عوامی پروفائل',
                  isSmall: true,
                  icon: const Icon(Icons.public_rounded, size: 18),
                  onPressed: onPublicView,
                ),
                AppPrimaryButton(
                  label: 'Edit Profile',
                  urduLabel: 'پروفائل میں ترمیم',
                  isSmall: true,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  onPressed: canEdit ? onEdit : null,
                ),
              ],
            );
            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  identity,
                  const SizedBox(height: AppSpacing.s4),
                  actions,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: identity),
                const SizedBox(width: AppSpacing.s4),
                actions,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AccountAccessSection extends StatelessWidget {
  const _AccountAccessSection({required this.user});

  final AuthUser user;

  String get _accountType {
    return '';
  }

  String get _accountStatus => switch (user.status) {
    'active' => 'Active',
    'suspended' => 'Suspended',
    'frozen' => 'Frozen',
    _ => 'Not available',
  };

  @override
  Widget build(BuildContext context) {
    return _ProfileSection(
      icon: Icons.manage_accounts_outlined,
      titleEn: 'Account Information',
      titleUr: 'اکاؤنٹ کی معلومات',
      children: [
        _DetailGrid(
          items: [
            _DetailData('Account Type', 'اکاؤنٹ کی قسم', _accountType),
            _DetailData('Account Status', 'اکاؤنٹ کی حیثیت', _accountStatus),
            _DetailData('Login Email', 'لاگ اِن ای میل', user.email),
            _DetailData(
              'Account ID',
              'اکاؤنٹ آئی ڈی',
              user.publicId.isNotEmpty
                  ? user.publicId
                  : shortAccountIdentifier(user.id, kind: 'TN'),
              wide: true,
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.icon,
    required this.titleEn,
    required this.titleUr,
    required this.children,
  });

  final IconData icon;
  final String titleEn;
  final String titleUr;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: AppColors.primary, size: 21),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: BilingualLabel(
                  english: titleEn,
                  urdu: titleUr,
                  englishStyle: AppTypography.h5,
                  urduStyle: AppTypography.urduHeading.copyWith(
                    color: AppColors.primary,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          const Divider(height: 1, color: AppColors.borderDefault),
          const SizedBox(height: AppSpacing.s4),
          ...children,
        ],
      ),
    );
  }
}

class _DetailData {
  const _DetailData(this.english, this.urdu, this.value, {this.wide = false});

  final String english;
  final String urdu;
  final String value;
  final bool wide;
}

class _DetailGrid extends StatelessWidget {
  const _DetailGrid({required this.items});

  final List<_DetailData> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 680;
        final gap = AppSpacing.s3;
        final half = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: items
              .map(
                (item) => SizedBox(
                  width: twoColumns && !item.wide ? half : constraints.maxWidth,
                  child: _DetailTile(data: item),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({required this.data});

  final _DetailData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BilingualLabel(
            english: data.english,
            urdu: data.urdu,
            englishStyle: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            urduStyle: AppTypography.urduLabel.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          SelectableText(data.value, style: AppTypography.body),
        ],
      ),
    );
  }
}

class _SmallLabel extends StatelessWidget {
  const _SmallLabel({required this.english, required this.urdu});

  final String english;
  final String urdu;

  @override
  Widget build(BuildContext context) {
    return BilingualLabel(
      english: english,
      urdu: urdu,
      englishStyle: AppTypography.bodySmall.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
      urduStyle: AppTypography.urduLabel.copyWith(
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _DescriptionBlock extends StatelessWidget {
  const _DescriptionBlock({
    required this.label,
    required this.value,
    this.rtl = false,
  });

  final String label;
  final String value;
  final bool rtl;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        ),
        const SizedBox(height: AppSpacing.s2),
        Container(
          padding: const EdgeInsets.all(AppSpacing.s4),
          decoration: BoxDecoration(
            color: AppColors.surfaceSunken,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Text(
            value.trim().isEmpty ? 'Not set' : value.trim(),
            style: rtl ? AppTypography.urduBody : AppTypography.body,
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            textAlign: rtl ? TextAlign.right : TextAlign.left,
          ),
        ),
      ],
    );
  }
}

class _AdmissionsSection extends StatelessWidget {
  const _AdmissionsSection({required this.raw});

  final String raw;

  @override
  Widget build(BuildContext context) {
    final data = _jsonMap(raw);
    final documents =
        (data['required_documents'] as List?)
            ?.map((item) => item.toString())
            .where((item) => item.trim().isNotEmpty)
            .toList() ??
        const <String>[];
    return _ProfileSection(
      icon: Icons.how_to_reg_outlined,
      titleEn: 'Admission Information',
      titleUr: 'داخلہ کی معلومات',
      children: [
        _DetailGrid(
          items: [
            _DetailData(
              'Applications',
              'درخواستیں',
              data['accepting_applications'] == true ? 'Open' : 'Closed',
            ),
            _DetailData(
              'Last Date',
              'آخری تاریخ',
              _value(data['last_date']?.toString()),
            ),
            _DetailData(
              'Entry Test',
              'داخلہ ٹیسٹ',
              _value(data['entry_test_date']?.toString()),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        const _SmallLabel(
          english: 'Required Documents',
          urdu: 'ضروری دستاویزات',
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(documents.isEmpty ? 'Not set' : documents.join(' · ')),
      ],
    );
  }
}

class _FilesSection extends StatelessWidget {
  const _FilesSection({
    required this.documents,
    required this.gallery,
    required this.syllabus,
  });

  final List<ProfileDocumentDto> documents;
  final List<ProfileDocumentDto> gallery;
  final List<SyllabusDocumentDto> syllabus;

  @override
  Widget build(BuildContext context) {
    return _ProfileSection(
      icon: Icons.folder_copy_outlined,
      titleEn: 'Files & Media',
      titleUr: 'فائلیں اور تصاویر',
      children: [
        _FileGroup(
          title: 'Registration Documents',
          urdu: 'رجسٹریشن دستاویزات',
          names: documents.map((file) => file.originalFilename).toList(),
          icon: Icons.description_outlined,
        ),
        const SizedBox(height: AppSpacing.s4),
        _FileGroup(
          title: 'Campus Gallery',
          urdu: 'کیمپس گیلری',
          names: gallery.map((file) => file.originalFilename).toList(),
          icon: Icons.photo_library_outlined,
        ),
        const SizedBox(height: AppSpacing.s4),
        _FileGroup(
          title: 'Syllabus Documents',
          urdu: 'نصاب کی دستاویزات',
          names: syllabus.map((file) => file.title).toList(),
          icon: Icons.menu_book_outlined,
        ),
      ],
    );
  }
}

class _FileGroup extends StatelessWidget {
  const _FileGroup({
    required this.title,
    required this.urdu,
    required this.names,
    required this.icon,
  });

  final String title;
  final String urdu;
  final List<String> names;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SmallLabel(english: title, urdu: urdu),
        const SizedBox(height: AppSpacing.s2),
        if (names.isEmpty)
          Text(
            'No files added',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        else
          ...names.map(
            (name) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s2),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.s3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSunken,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Icon(icon, color: AppColors.primary, size: 20),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(child: Text(name)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProfileViewSkeleton extends StatelessWidget {
  const _ProfileViewSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TenantSubpageHeader(
          fallbackRoute: Routes.tenantDashboard,
          titleEn: 'Institution Profile',
          titleUr: 'ادارے کا پروفائل',
        ),
        Expanded(
          child: TenantScrollBody(
            child: Column(
              children: List.generate(
                5,
                (_) => const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.s3),
                  child: AppSkeletonCard(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

String _institutionType(InstitutionType type) => switch (type) {
  InstitutionType.madrasaOnly => 'Madrasa',
  InstitutionType.hybrid => 'Hybrid Madrasa & School',
};

String _locationSummary(LocationDto? location) {
  return '';
}

String _value(String? value) =>
    value == null || value.trim().isEmpty ? 'Not set' : value.trim();

String _date(DateTime? value) =>
    value == null ? 'Not set' : AppDateFormatter.formatDate(value);

Map<String, dynamic> _jsonMap(String raw) {
  return {};
}
