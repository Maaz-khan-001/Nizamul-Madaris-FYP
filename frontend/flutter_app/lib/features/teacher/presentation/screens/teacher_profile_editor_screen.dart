import '../../../../providers/app_providers.dart';
import '../../../../shared/widgets/layout/responsive_layout.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_guards.dart';
import '../../../../core/models/reference_dto.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../data/models/teacher_dto.dart';
import '../providers/teacher_providers.dart';
import '../widgets/teacher_avatar.dart';
import '../widgets/teacher_subpage_header.dart';

class TeacherProfileEditorScreen extends ConsumerStatefulWidget {
  const TeacherProfileEditorScreen({super.key});

  @override
  ConsumerState<TeacherProfileEditorScreen> createState() =>
      _TeacherProfileEditorScreenState();
}

class _TeacherProfileEditorScreenState
    extends ConsumerState<TeacherProfileEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameCtrl = TextEditingController();
  final _fullNameUrduCtrl = TextEditingController();
  final _qualificationsCtrl = TextEditingController();
  final _yearsExpCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();

  String? _selectedMaslakId;
  String? _selectedMaslakName;
  String? _selectedLocationId;
  String? _selectedLocationLabel;

  bool _availability = true;
  bool _isSaving = false;

  bool _userEditedUrduName = false;

  PlatformFile? _uploadedPhotoFile;

  final List<String> _selectedSubjectIds = [];
  final List<String> _selectedSubjectNames = [];

  @override
  void initState() {
    super.initState();
    _fullNameCtrl.addListener(_onEnglishNameChanged);
  }

  @override
  void dispose() {
    _fullNameCtrl.removeListener(_onEnglishNameChanged);
    _fullNameCtrl.dispose();
    _fullNameUrduCtrl.dispose();
    _qualificationsCtrl.dispose();
    _yearsExpCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  String _formatCityName(LocationReferenceDto loc) {
    return '';
  }

  void _onEnglishNameChanged() {}

  void _initFormFields(TeacherProfileDto? profile) {}

  Future<void> _pickProfilePhoto() async {}

  Future<void> _handleSave() async {}

  void _showAddSubjectDialog(List<ReferenceItemDto> availableSubjects) {}

  Widget _buildPhotoPreview(TeacherProfileDto? profile) {
    if (_uploadedPhotoFile != null) {
      if (!kIsWeb && _uploadedPhotoFile!.path != null) {
        return ClipOval(
          child: Image.file(
            File(_uploadedPhotoFile!.path!),
            width: 80,
            height: 80,
            fit: BoxFit.cover,
          ),
        );
      } else if (_uploadedPhotoFile!.bytes != null) {
        return ClipOval(
          child: Image.memory(
            _uploadedPhotoFile!.bytes!,
            width: 80,
            height: 80,
            fit: BoxFit.cover,
          ),
        );
      }
    }
    return TeacherAvatar(profile: profile, size: 80);
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(teacherProfileProvider);
    final refDataAsync = ref.watch(registrationReferenceDataProvider);

    return TeacherSubpageScaffold(
      header: const TeacherSubpageHeader(
        fallbackRoute: Routes.teacherProfile,
        titleEn: 'Edit Profile',
        titleUr: 'پروفائل میں ترمیم',
      ),
      body: SingleChildScrollView(
        child: ResponsivePageWidth(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
            child: Form(
              key: _formKey,
              child: profileAsync.when(
                data: (profile) {
                  _initFormFields(profile);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (profile != null) ...[
                        Row(
                          children: [
                            Icon(
                              profile.status == 'approved'
                                  ? Icons.verified
                                  : Icons.hourglass_top,
                              size: 16,
                              color: profile.status == 'approved'
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            Expanded(
                              child: Text(
                                profile.status == 'approved'
                                    ? 'Approved version'
                                    : 'Version under review',
                                style: AppTypography.bodySmall.copyWith(
                                  color: profile.status == 'approved'
                                      ? AppColors.success
                                      : AppColors.warning,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s3),
                      ],

                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Center(
                              child: Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  _buildPhotoPreview(profile),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: InkWell(
                                      onTap: _isSaving
                                          ? null
                                          : _pickProfilePhoto,
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt_outlined,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            Text(
                              'Profile Picture / تصویر',
                              style: AppTypography.bodySmall.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _uploadedPhotoFile != null
                                  ? 'Selected: ${_uploadedPhotoFile!.name}'
                                  : 'Upload a clear headshot photo (JPG or PNG)',
                              style: AppTypography.caption.copyWith(
                                color: _uploadedPhotoFile != null
                                    ? AppColors.success
                                    : AppColors.textSecondary,
                                fontWeight: _uploadedPhotoFile != null
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            OutlinedButton.icon(
                              onPressed: _isSaving ? null : _pickProfilePhoto,
                              icon: const Icon(
                                Icons.add_a_photo_outlined,
                                size: 16,
                              ),
                              label: Text(
                                _uploadedPhotoFile != null
                                    ? 'Change Photo'
                                    : 'Upload Photo',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s6),

                      if (profile?.nextUpdateAllowedAt != null) ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.s4),
                          decoration: BoxDecoration(
                            color: AppColors.warningSubtle,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: AppColors.warning.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline,
                                color: AppColors.warning,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Next Profile Update Window',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.warning,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Platform updates are rate-limited to once every 3 months. Next window opens: ${profile!.nextUpdateAllowedAt.toString().split(' ').first}',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      'اگلی پروفائل اپ ڈیٹ کا وقت ابھی باقی ہے',
                                      style: AppTypography.urduLabel.copyWith(
                                        color: AppColors.primary,
                                      ),
                                      textDirection: TextDirection.rtl,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                      ],

                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Identity & Location',
                              style: AppTypography.h4,
                            ),
                            Text(
                              'شناخت اور مقام',
                              style: AppTypography.urduLabel.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            TextFormField(
                              controller: _fullNameCtrl,
                              enabled: !_isSaving,
                              decoration: const InputDecoration(
                                labelText: 'Full name (English) *',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Full name is required';
                                }
                                if (v.trim().length < 3) {
                                  return 'Name must be at least 3 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            TextFormField(
                              controller: _fullNameUrduCtrl,
                              enabled: !_isSaving,
                              textDirection: TextDirection.rtl,
                              decoration: const InputDecoration(
                                labelText: 'نام (اردو) *',
                                hintText:
                                    'نام لکھیں یا انگریزی سے خود بخود تبدیل ہو جائے گا',
                                prefixIcon: Icon(Icons.translate),
                              ),
                              onChanged: (_) {
                                _userEditedUrduName = true;
                              },
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            refDataAsync.when(
                              data: (refData) {
                                final locations = refData.locations;
                                LocationReferenceDto? matchLoc;
                                if (_selectedLocationId != null) {
                                  matchLoc = locations
                                      .cast<LocationReferenceDto?>()
                                      .firstWhere(
                                        (l) => l?.id == _selectedLocationId,
                                        orElse: () => null,
                                      );
                                }
                                if (matchLoc == null &&
                                    _selectedLocationLabel != null) {
                                  matchLoc = locations
                                      .cast<LocationReferenceDto?>()
                                      .firstWhere(
                                        (l) =>
                                            l?.label == _selectedLocationLabel,
                                        orElse: () => null,
                                      );
                                }

                                return DropdownButtonFormField<
                                  LocationReferenceDto
                                >(
                                  initialValue: matchLoc,
                                  decoration: const InputDecoration(
                                    labelText: 'Location *',
                                    prefixIcon: Icon(
                                      Icons.location_on_outlined,
                                    ),
                                  ),
                                  isExpanded: true,
                                  items: locations.map((loc) {
                                    return DropdownMenuItem<
                                      LocationReferenceDto
                                    >(
                                      value: loc,
                                      child: Text(
                                        _formatCityName(loc),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: _isSaving
                                      ? null
                                      : (val) {
                                          if (val != null) {
                                            setState(() {
                                              _selectedLocationId = val.id;
                                              _selectedLocationLabel =
                                                  _formatCityName(val);
                                            });
                                          }
                                        },
                                  validator: (_) =>
                                      _selectedLocationId == null &&
                                          _selectedLocationLabel == null
                                      ? 'Please select a location'
                                      : null,
                                );
                              },
                              loading: () => const LinearProgressIndicator(),
                              error: (_, _) => TextFormField(
                                initialValue: _selectedLocationLabel ?? '',
                                enabled: !_isSaving,
                                decoration: const InputDecoration(
                                  labelText: 'Location',
                                  prefixIcon: Icon(Icons.location_on_outlined),
                                ),
                                onChanged: (v) => _selectedLocationLabel = v,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            refDataAsync.when(
                              data: (refData) {
                                final maslakList = refData.maslak;
                                ReferenceItemDto? matchMaslak;
                                if (_selectedMaslakId != null) {
                                  matchMaslak = maslakList
                                      .cast<ReferenceItemDto?>()
                                      .firstWhere(
                                        (m) => m?.id == _selectedMaslakId,
                                        orElse: () => null,
                                      );
                                }
                                if (matchMaslak == null &&
                                    _selectedMaslakName != null) {
                                  matchMaslak = maslakList
                                      .cast<ReferenceItemDto?>()
                                      .firstWhere(
                                        (m) => m?.name == _selectedMaslakName,
                                        orElse: () => null,
                                      );
                                }

                                return DropdownButtonFormField<
                                  ReferenceItemDto
                                >(
                                  initialValue: matchMaslak,
                                  decoration: const InputDecoration(
                                    labelText: 'Maslak *',
                                    prefixIcon: Icon(Icons.mosque_outlined),
                                  ),
                                  items: maslakList.map((m) {
                                    return DropdownMenuItem<ReferenceItemDto>(
                                      value: m,
                                      child: Text(m.name),
                                    );
                                  }).toList(),
                                  onChanged: _isSaving
                                      ? null
                                      : (val) {
                                          if (val != null) {
                                            setState(() {
                                              _selectedMaslakId = val.id;
                                              _selectedMaslakName = val.name;
                                            });
                                          }
                                        },
                                  validator: (_) =>
                                      _selectedMaslakId == null &&
                                          _selectedMaslakName == null
                                      ? 'Please select a maslak'
                                      : null,
                                );
                              },
                              loading: () => const LinearProgressIndicator(),
                              error: (_, _) => TextFormField(
                                initialValue: _selectedMaslakName ?? '',
                                enabled: !_isSaving,
                                decoration: const InputDecoration(
                                  labelText: 'Maslak',
                                  prefixIcon: Icon(Icons.mosque_outlined),
                                ),
                                onChanged: (v) => _selectedMaslakName = v,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s6),

                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Professional Details',
                              style: AppTypography.h4,
                            ),
                            Text(
                              'پیشہ ورانہ معلومات',
                              style: AppTypography.urduLabel.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            TextFormField(
                              controller: _qualificationsCtrl,
                              enabled: !_isSaving,
                              decoration: const InputDecoration(
                                labelText:
                                    'Qualifications (e.g. Shahadat-ul-Alamiyah) *',
                                prefixIcon: Icon(Icons.school_outlined),
                              ),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Qualifications are required'
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            TextFormField(
                              controller: _yearsExpCtrl,
                              enabled: !_isSaving,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Years of Experience *',
                                prefixIcon: Icon(Icons.work_history_outlined),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Experience is required';
                                }
                                final val = int.tryParse(v.trim());
                                if (val == null || val < 0 || val > 60) {
                                  return 'Enter valid years (0-60)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Subjects capable of teaching',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s2),
                                Wrap(
                                  spacing: AppSpacing.s2,
                                  runSpacing: AppSpacing.s2,
                                  children: [
                                    ..._selectedSubjectNames
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                          final idx = entry.key;
                                          final name = entry.value;
                                          return Chip(
                                            label: Text(name),
                                            deleteIcon: const Icon(
                                              Icons.close,
                                              size: 14,
                                            ),
                                            onDeleted: _isSaving
                                                ? null
                                                : () {
                                                    setState(() {
                                                      _selectedSubjectNames
                                                          .removeAt(idx);
                                                      if (idx <
                                                          _selectedSubjectIds
                                                              .length) {
                                                        _selectedSubjectIds
                                                            .removeAt(idx);
                                                      }
                                                    });
                                                  },
                                          );
                                        }),
                                    ActionChip(
                                      avatar: const Icon(Icons.add, size: 16),
                                      label: const Text('Add Subject'),
                                      onPressed: _isSaving
                                          ? null
                                          : () {
                                              final refData =
                                                  refDataAsync.asData?.value;
                                              if (refData != null) {
                                                _showAddSubjectDialog(
                                                  refData.subjects,
                                                );
                                              } else {
                                                AppToast.show(
                                                  context,
                                                  'مضامین لوڈ ہو رہے ہیں، کچھ لمحے انتظار کریں۔',
                                                  type: ToastType.neutral,
                                                );
                                              }
                                            },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s4),

                            AppTextField(
                              label: 'Bio / Brief Description',
                              urduLabel: 'تعارف',
                              leadingIcon: const Icon(Icons.notes_outlined),
                              controller: _bioCtrl,
                              readOnly: _isSaving,
                              maxLines: 3,
                              showLanguageToggle: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s6),

                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Availability & Visibility',
                              style: AppTypography.h4,
                            ),
                            const SizedBox(height: AppSpacing.s3),

                            SwitchListTile(
                              title: const Text('Available for new positions'),
                              subtitle: const Text(
                                'Matching institutions can see you as available.',
                              ),
                              value: _availability,
                              onChanged: _isSaving
                                  ? null
                                  : (val) =>
                                        setState(() => _availability = val),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s6),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  context.go(Routes.teacherProfile),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s4),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isSaving ? null : _handleSave,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.s4,
                                ),
                              ),
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Save Changes'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.s8),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, _) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text('Error loading profile', style: AppTypography.h4),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'پروفائل لوڈ نہیں ہو سکا',
                        style: AppTypography.urduLabel.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      ElevatedButton.icon(
                        onPressed: () => ref.refresh(teacherProfileProvider),
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
