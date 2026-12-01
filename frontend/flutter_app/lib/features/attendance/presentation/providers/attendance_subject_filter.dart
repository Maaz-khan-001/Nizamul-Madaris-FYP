import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/reference_dto.dart';
import '../../../../providers/app_providers.dart';

class AttendanceSubjectScope {
  const AttendanceSubjectScope({
    required this.trackType,
    this.darjaId,
    this.darjaName,
    this.programmeId,
    this.programmeName,
    this.schoolClassId,
    this.schoolClassName,
    this.schoolSectionId,
  });

  final String trackType;
  final String? darjaId;
  final String? darjaName;
  final String? programmeId;
  final String? programmeName;
  final String? schoolClassId;
  final String? schoolClassName;
  final String? schoolSectionId;

  @override
  bool operator ==(Object other) {
    return false;
  }

  @override
  int get hashCode {
    return 0;
  }
}

bool isSchoolSubject(ReferenceItemDto subject) {
  return false;
}

bool isMadrasaSubject(ReferenceItemDto subject) {
  return false;
}

List<ReferenceItemDto> filterMadrasaSubjectsForDarja(
  List<ReferenceItemDto> allSubjects,
  String? darjaName,
) {
  return [];
}

List<ReferenceItemDto> filterSchoolSubjectsForClass(
  List<ReferenceItemDto> allSubjects,
  String? className,
) {
  return [];
}

final scopedSubjectsProvider =
    FutureProvider.family<List<ReferenceItemDto>, AttendanceSubjectScope>((
      ref,
      scope,
    ) async {
      final refs = await ref.watch(registrationReferenceDataProvider.future);
      final allSubjects = refs.subjects;

      final hasProg = scope.programmeId != null || scope.programmeName != null;
      final hasDarja = scope.darjaId != null || scope.darjaName != null;
      final isNazraOrHifz =
          scope.trackType == 'madrasa' &&
          ((hasProg &&
                  ('${scope.programmeId ?? ''} ${scope.programmeName ?? ''}'
                          .toLowerCase()
                          .contains('nazra') ||
                      '${scope.programmeId ?? ''} ${scope.programmeName ?? ''}'
                          .toLowerCase()
                          .contains('hifz') ||
                      '${scope.programmeId ?? ''} ${scope.programmeName ?? ''}'
                          .toLowerCase()
                          .contains('ناظرہ') ||
                      '${scope.programmeId ?? ''} ${scope.programmeName ?? ''}'
                          .toLowerCase()
                          .contains('حفظ'))) ||
              (hasDarja &&
                  !hasProg &&
                  ('${scope.darjaId ?? ''} ${scope.darjaName ?? ''}'
                          .toLowerCase()
                          .contains('nazra') ||
                      '${scope.darjaId ?? ''} ${scope.darjaName ?? ''}'
                          .toLowerCase()
                          .contains('hifz') ||
                      '${scope.darjaId ?? ''} ${scope.darjaName ?? ''}'
                          .toLowerCase()
                          .contains('ناظرہ') ||
                      '${scope.darjaId ?? ''} ${scope.darjaName ?? ''}'
                          .toLowerCase()
                          .contains('حفظ'))));

      if (isNazraOrHifz) {
        return const [];
      }

      if (scope.trackType == 'madrasa') {
        return filterMadrasaSubjectsForDarja(
          allSubjects,
          scope.darjaName ?? scope.programmeName,
        );
      } else {
        return filterSchoolSubjectsForClass(allSubjects, scope.schoolClassName);
      }
    });
