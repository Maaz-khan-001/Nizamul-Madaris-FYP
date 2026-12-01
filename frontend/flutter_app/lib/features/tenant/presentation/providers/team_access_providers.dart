import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/app_providers.dart';
import '../../data/repositories/team_access_repository.dart';

final teamAccessRepositoryProvider = Provider<TeamAccessRepository>((ref) {
  ref.watch(activeTenantIdProvider);
  return TeamAccessRepository(api: ref.watch(apiClientProvider));
});

final teamRoleMatrixProvider = FutureProvider<List<TeamRoleDto>>((ref) {
  return ref.watch(teamAccessRepositoryProvider).roleMatrix();
});

class TeamAccessData {
  const TeamAccessData({required this.members, required this.grants});

  final List<TeamMemberAccessDto> members;
  final List<TeamPermissionGrantDto> grants;
}

final teamAccessProvider = FutureProvider<TeamAccessData>((ref) async {
  final repository = ref.watch(teamAccessRepositoryProvider);
  final values = await Future.wait([
    repository.listMembers(),
    repository.listGrants(),
  ]);
  return TeamAccessData(
    members: values[0] as List<TeamMemberAccessDto>,
    grants: values[1] as List<TeamPermissionGrantDto>,
  );
});
