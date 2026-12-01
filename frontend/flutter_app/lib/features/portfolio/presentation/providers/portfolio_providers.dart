import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/app_providers.dart';
import '../../data/models/portfolio_dto.dart';
import '../../data/repositories/portfolio_repository.dart';

final portfolioRepositoryProvider = Provider<PortfolioRepository>((ref) {
  final api = ref.watch(apiClientProvider);
  return PortfolioRepository(api: api);
});

typedef PortfolioTrackRequest = ({String studentId, String? trackType});

final studentPortfolioHomeProvider = FutureProvider.autoDispose
    .family<StudentPortfolioHomeDto, String>((ref, studentId) async {
      final repo = ref.watch(portfolioRepositoryProvider);
      return repo.getStudentPortfolioHome(studentId);
    });

final myPortfolioHomeProvider =
    FutureProvider.autoDispose<StudentPortfolioHomeDto>((ref) async {
      ref.keepAlive();
      final repo = ref.watch(portfolioRepositoryProvider);
      return repo.getMyPortfolioHome();
    });

final trackedStudentPortfolioHomeProvider = FutureProvider.autoDispose
    .family<StudentPortfolioHomeDto, PortfolioTrackRequest>((ref, request) {
      return ref
          .watch(portfolioRepositoryProvider)
          .getStudentPortfolioHome(
            request.studentId,
            trackType: request.trackType,
          );
    });

final trackedMyPortfolioHomeProvider = FutureProvider.autoDispose
    .family<StudentPortfolioHomeDto, String?>((ref, trackType) {
      return ref
          .watch(portfolioRepositoryProvider)
          .getMyPortfolioHome(trackType: trackType);
    });

final studentAcademicHistoryProvider = FutureProvider.autoDispose
    .family<StudentAcademicHistoryDto, String>((ref, studentId) async {
      final repo = ref.watch(portfolioRepositoryProvider);
      return repo.getAcademicHistory(studentId);
    });

final trackedStudentAcademicHistoryProvider = FutureProvider.autoDispose
    .family<StudentAcademicHistoryDto, PortfolioTrackRequest>((ref, request) {
      return ref
          .watch(portfolioRepositoryProvider)
          .getAcademicHistory(request.studentId, trackType: request.trackType);
    });

final studentDisciplineAchievementsProvider = FutureProvider.autoDispose
    .family<StudentDisciplineAchievementsDto, String>((ref, studentId) async {
      final repo = ref.watch(portfolioRepositoryProvider);
      return repo.getDisciplineAndAchievements(studentId);
    });

class DisciplineAchievementsController {
  DisciplineAchievementsController(this.ref, this.studentId);

  final Ref ref;
  final String studentId;

  Future<bool> createDiscipline({
    required String category,
    required String date,
    required String description,
  }) async {
    return false;
  }

  Future<bool> updateDiscipline(
    String entryId, {
    String? category,
    String? date,
    String? description,
  }) async {
    return false;
  }

  Future<bool> deleteDiscipline(String entryId) async {
    return false;
  }

  Future<bool> createAchievement({
    required String title,
    required String date,
    required String description,
    String? awardedBy,
  }) async {
    return false;
  }

  Future<bool> updateAchievement(
    String entryId, {
    String? title,
    String? date,
    String? description,
    String? awardedBy,
  }) async {
    return false;
  }

  Future<bool> deleteAchievement(String entryId) async {
    return false;
  }
}

final disciplineAchievementsControllerProvider = Provider.autoDispose
    .family<DisciplineAchievementsController, String>(
      (ref, studentId) => DisciplineAchievementsController(ref, studentId),
    );
