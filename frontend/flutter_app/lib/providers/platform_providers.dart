import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/presentation/providers/auth_notifier.dart';
import '../models/platform_models.dart';
import '../services/auth/auth_models.dart';
import '../services/rbac/rbac_helper.dart';
import 'app_providers.dart';

final featureFlagsProvider =
    AsyncNotifierProvider<FeatureFlagsNotifier, FeatureFlags>(
      FeatureFlagsNotifier.new,
    );

class FeatureFlagsNotifier extends AsyncNotifier<FeatureFlags> {
  @override
  Future<FeatureFlags> build() async {
    return ref.read(authRepositoryProvider).fetchFeatureFlags();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).fetchFeatureFlags(),
    );
  }
}

final isTenantWriteLockedProvider = Provider<bool>((ref) {
  return ref.watch(rbacProvider).isTenantWriteLocked;
});

final rbacProvider = NotifierProvider<RbacNotifier, RbacHelper>(
  RbacNotifier.new,
);

class RbacNotifier extends Notifier<RbacHelper> {
  @override
  RbacHelper build() {
    ref.listen(authStateProvider, (prev, next) {
      final auth = next.asData?.value;
      if (auth is! Authenticated) {
        state = RbacHelper();
      } else {
        _loadFromServer();
      }
    }, fireImmediately: true);

    final auth = ref.watch(authStateProvider).asData?.value;
    if (auth is Authenticated) {
      return _rbacFromAuthUser(auth.user);
    }
    return RbacHelper();
  }

  Future<void> _loadFromServer() async {}

  RbacHelper _rbacFromAuthUser(AuthUser user) {
    return RbacHelper.fromJson(const <String, dynamic>{});
  }

  void update(RbacHelper helper) => state = helper;

  Future<void> refresh() => _loadFromServer();
}
