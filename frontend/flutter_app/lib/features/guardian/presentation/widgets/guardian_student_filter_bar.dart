import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/reference_dto.dart';
import '../../../../localization/app_strings.dart';
import '../../../../providers/app_providers.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../../theme/app_theme_tokens.dart';
import '../../../tenant/data/models/module2_dto.dart';
import '../../../tenant/presentation/providers/module2_notifier.dart';
import '../providers/guardian_comm_notifier.dart';

class GuardianStudentFilterBar extends ConsumerWidget {
  const GuardianStudentFilterBar({
    super.key,
    this.darjasOverride,
    this.classesOverride,
  });

  final List<DarjaReferenceDto>? darjasOverride;
  final List<SchoolClassDto>? classesOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isHybrid = ref.watch(isHybridInstitutionProvider);
    final filter = ref.watch(guardianStudentFilterProvider);
    final notifier = ref.read(guardianStudentFilterProvider.notifier);
    final darjas =
        darjasOverride ??
        ref
            .watch(registrationReferenceDataProvider)
            .asData
            ?.value
            .darjaLevels ??
        const <DarjaReferenceDto>[];
    final classes =
        classesOverride ??
        ref.watch(schoolClassListProvider).asData?.value ??
        const <SchoolClassDto>[];
    final scopes = schoolClassScopes(classes);

    final showDarja = !isHybrid || filter.track == 'madrasa';
    final showClass = isHybrid && filter.track == 'school';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isHybrid) ...[
          InstitutionTrackSelector(
            value: filter.track,
            includeAll: true,
            onChanged: notifier.setTrack,
          ),
          const SizedBox(height: AppSpacing.s3),
        ],
        if (showDarja && darjas.isNotEmpty)
          DropdownButtonFormField<String?>(
            key: const ValueKey('guardian-filter-darja'),
            initialValue: filter.darjaId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText:
                  '${AppStrings.guardianFilterDarja.en} / ${AppStrings.guardianFilterDarja.ur}',
              prefixIcon: const Icon(Icons.layers_outlined),
            ),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(AppStrings.guardianFilterAllDarja.en),
              ),
              for (final d in darjas)
                DropdownMenuItem<String?>(
                  value: d.id,
                  child: Text(
                    d.localizedTitle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: notifier.setDarja,
          ),
        if (showClass)
          DropdownButtonFormField<String?>(
            key: const ValueKey('guardian-filter-class'),
            initialValue: filter.schoolClassId == null
                ? null
                : '${filter.schoolClassId}:${filter.schoolSectionId ?? ''}',
            isExpanded: true,
            decoration: InputDecoration(
              labelText:
                  '${AppStrings.guardianFilterClass.en} / ${AppStrings.guardianFilterClass.ur}',
              prefixIcon: const Icon(Icons.class_outlined),
            ),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(AppStrings.guardianFilterAllClasses.en),
              ),
              for (final scope in scopes)
                DropdownMenuItem<String?>(
                  value: scope.key,
                  child: Text(scope.label, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (key) {
              if (key == null) {
                notifier.setSchoolScope(null, null);
                return;
              }
              final scope = scopes.firstWhere((s) => s.key == key);
              notifier.setSchoolScope(scope.schoolClass.id, scope.section?.id);
            },
          ),
        if (filter.isActive)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppTextButton(
              label: AppStrings.guardianFilterClear.en,
              onPressed: notifier.clear,
            ),
          ),
      ],
    );
  }
}
