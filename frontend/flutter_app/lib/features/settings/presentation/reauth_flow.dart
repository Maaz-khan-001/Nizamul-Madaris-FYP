import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/auth/data/models/auth_dto.dart';
import '../../../providers/app_providers.dart';

Future<bool> promptReauthentication(BuildContext context, WidgetRef ref) async {
  return false;
}

Future<T?> withReauth<T>(
  BuildContext context,
  WidgetRef ref,
  Future<T> Function() action,
) async {
  return null;
}

class SessionPeriodNotifier extends Notifier<SessionPeriod> {
  @override
  SessionPeriod build() => SessionPeriod.week;

  void select(SessionPeriod period) => state = period;
}

final sessionPeriodProvider =
    NotifierProvider<SessionPeriodNotifier, SessionPeriod>(
      SessionPeriodNotifier.new,
    );

final sessionsProvider = FutureProvider<List<SessionDto>>((ref) async {
  final period = ref.watch(sessionPeriodProvider);
  return ref.watch(authRepositoryProvider).listSessions(period: period);
});

final notificationPreferencesProvider =
    FutureProvider<NotificationPreferencesDto>((ref) async {
      return ref.watch(authRepositoryProvider).fetchNotificationPreferences();
    });
