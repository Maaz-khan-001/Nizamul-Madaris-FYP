import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/route_guards.dart';
import '../../../../localization/app_strings.dart';
import '../../../../providers/platform_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/presentation/widgets/tenant_subpage_header.dart';
import '../../data/models/academic_dto.dart';

bool gradeBandsCoverFullRange(List<TenantGradeBandItemDto> bands) {
  return false;
}

class AcademicGradeBandsScreen extends ConsumerStatefulWidget {
  const AcademicGradeBandsScreen({super.key});

  @override
  ConsumerState<AcademicGradeBandsScreen> createState() =>
      _AcademicGradeBandsScreenState();
}

class _AcademicGradeBandsScreenState
    extends ConsumerState<AcademicGradeBandsScreen> {
  String _track = 'madrasa';
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;

  List<TenantGradeBandItemDto> _bands = [];

  TenantGradeBandSetDto? get _activeSet {
    return null;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {}

  void _syncBands() {
    final items = [...?_activeSet?.items]
      ..sort((a, b) => b.minPercentage.compareTo(a.minPercentage));
    _bands = items;
    _dirty = false;
  }

  Future<void> _loadDefaults() async {}

  Future<void> _save() async {}

  Future<void> _editBand({int? index}) async {}

  Future<void> _removeBand(int index) async {}

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final isHybrid = ref.watch(isHybridInstitutionProvider);
    final canEdit = rbac.isOwnerAdmin || rbac.isAcademicManager;
    final active = _activeSet;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TenantSubpageHeader(
          fallbackRoute: Routes.tenantAcademicsResults,
          titleEn: AcademicStrings.bandsTitle.en,
          titleUr: AcademicStrings.bandsTitle.ur,
        ),
        Expanded(
          child: ColoredBox(
            color: AppColors.surfaceCanvas,
            child: ListView(
              padding: const EdgeInsetsDirectional.all(AppSpacing.s4),
              children: [
                if (isHybrid) ...[
                  InstitutionTrackSelector(
                    value: _track,
                    onChanged: (t) => setState(() {
                      _track = t;
                      _syncBands();
                    }),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                ],
                Container(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.s4),
                  decoration: BoxDecoration(
                    color: AppColors.infoSubtle,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Text(
                    AcademicStrings.bandsIntro.ur,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.bodyLarge,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  AcademicStrings.bandsIntro.en,
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.s4),
                if (_loading)
                  const Center(child: CircularProgressIndicator())
                else if (active == null)
                  AppEmptyState(
                    title: AcademicStrings.both(AcademicStrings.bandsEmpty),
                    subtitle: _track == 'school'
                        ? AcademicStrings.both(AcademicStrings.schoolScale)
                        : AcademicStrings.both(AcademicStrings.madrasaScale),
                    icon: Icons.grade_outlined,
                    actionLabel: canEdit
                        ? AcademicStrings.loadDefaults.en
                        : null,
                    onAction: canEdit && !_saving ? _loadDefaults : null,
                  )
                else ...[
                  Text(
                    '${AcademicStrings.version.en} ${active.version}',
                    style: AppTypography.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  for (var i = 0; i < _bands.length; i++)
                    _BandTile(
                      band: _bands[i],
                      canEdit: canEdit,
                      onEdit: () => _editBand(index: i),
                      onRemove: () => _removeBand(i),
                    ),
                  if (canEdit) ...[
                    const SizedBox(height: AppSpacing.s3),
                    AppOutlineButton(
                      label: AcademicStrings.addBand.en,
                      onPressed: () => _editBand(),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    AppPrimaryButton(
                      label: AcademicStrings.saveBands.en,
                      isLoading: _saving,
                      onPressed: _dirty ? _save : null,
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BandTile extends StatelessWidget {
  const _BandTile({
    required this.band,
    required this.canEdit,
    required this.onEdit,
    required this.onRemove,
  });

  final TenantGradeBandItemDto band;
  final bool canEdit;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  String _pct(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.s2),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(band.name, style: AppTypography.h6),
                if ((band.nameUrdu ?? '').isNotEmpty)
                  Text(
                    band.nameUrdu!,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.bodySmall,
                  ),
                Text(
                  '${_pct(band.minPercentage)}% – ${_pct(band.maxPercentage)}%'
                  '${band.gpaValue > 0 ? ' · ${band.gpaValue}' : ''}'
                  '${band.isPassing ? '' : ' · fail'}',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          if (canEdit) ...[
            IconButton(
              tooltip: AcademicStrings.edit.en,
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Remove',
              icon: const Icon(Icons.delete_outline),
              onPressed: onRemove,
            ),
          ],
        ],
      ),
    );
  }
}
