import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/presentation/providers/auth_notifier.dart';
import '../providers/platform_providers.dart';
import '../services/auth/auth_models.dart';
import 'app_providers.dart';

enum AppPanelMode {
  tenant,
  teacher,
  public,
  admin;

  static AppPanelMode fromString(String? value) => switch (value) {
    'tenant' => AppPanelMode.tenant,
    'teacher' => AppPanelMode.teacher,
    'public' => AppPanelMode.public,
    'admin' => AppPanelMode.admin,
    _ => AppPanelMode.tenant,
  };

  String get storageValue => name;
}

final panelModeProvider = NotifierProvider<PanelModeNotifier, AppPanelMode>(
  PanelModeNotifier.new,
);

final workspaceChoiceRequiredProvider =
    NotifierProvider<WorkspaceChoiceNotifier, bool>(
      WorkspaceChoiceNotifier.new,
    );

class WorkspaceChoiceNotifier extends Notifier<bool> {
  @override
  bool build() {
    ref.listen(authStateProvider, (previous, next) {
      final wasAuthenticated = previous?.asData?.value is Authenticated;
      final current = next.asData?.value;
      if (!wasAuthenticated &&
          current is Authenticated &&
          _needsChoice(current.user)) {
        state = true;
        ref
            .read(panelModeProvider.notifier)
            .setMode(_primaryMode(current.user));
      }
      if (current is Unauthenticated) state = false;
    });
    final current = ref.read(authStateProvider).asData?.value;
    return current is Authenticated && _needsChoice(current.user);
  }

  void choose(AppPanelMode mode) {
    state = false;
    ref.read(panelModeProvider.notifier).setMode(mode);
  }

  bool _needsChoice(AuthUser user) {
    return false;
  }

  AppPanelMode _primaryMode(AuthUser user) =>
      user.isTeacher ? AppPanelMode.teacher : AppPanelMode.tenant;
}

class PanelModeNotifier extends Notifier<AppPanelMode> {
  @override
  AppPanelMode build() {
    ref.listen(authStateProvider, (previous, next) => _syncDefault());
    Future.microtask(loadFromStorage);
    return AppPanelMode.tenant;
  }

  Future<void> loadFromStorage() async {}

  Future<void> setMode(AppPanelMode mode) async {
    state = mode;
    await ref.read(secureStorageProvider).savePanelMode(mode.storageValue);
  }

  Future<void> togglePublicPreview() async {
    if (state == AppPanelMode.public) {
      await setMode(_primaryModeForUser());
    } else {
      await setMode(AppPanelMode.public);
    }
  }

  AppPanelMode _primaryModeForUser() {
    throw UnimplementedError();
  }

  void _syncDefault() {}
}

final primaryPanelModeProvider = Provider<AppPanelMode>((ref) {
  final auth = ref.watch(authStateProvider).asData?.value;
  if (auth is Authenticated &&
      auth.user.isAdmin &&
      auth.user.hasTenantStaffAccess) {
    return AppPanelMode.tenant;
  }
  if (auth is Authenticated && auth.user.isTeacher) {
    return AppPanelMode.teacher;
  }
  if (auth is Authenticated && auth.user.isAdmin) {
    return AppPanelMode.admin;
  }
  return AppPanelMode.tenant;
});

final inactivePanelBadgeCountProvider = Provider<int>((ref) {
  return 0;
});

final isPublicPreviewProvider = Provider<bool>((ref) {
  return ref.watch(panelModeProvider) == AppPanelMode.public;
});

final isWebAdminSurfaceProvider = Provider<bool>((ref) {
  return kIsWeb &&
      ref.watch(authStateProvider).asData?.value != null &&
      ref.watch(rbacProvider).hasAnyPlatformRole;
});
