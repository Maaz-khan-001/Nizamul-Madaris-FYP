import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/enums/track_type.dart';
import '../providers/app_providers.dart';
import '../providers/platform_providers.dart';

final activeTrackTypeProvider =
    NotifierProvider<ActiveTrackTypeNotifier, TrackType?>(
      ActiveTrackTypeNotifier.new,
    );

class ActiveTrackTypeNotifier extends Notifier<TrackType?> {
  @override
  TrackType? build() {
    final hybrid = ref.watch(rbacProvider).isHybridTenant;
    if (!hybrid) return null;
    Future.microtask(_hydrateFromStorage);
    return TrackType.madrasa;
  }

  Future<void> _hydrateFromStorage() async {}

  Future<void> setTrack(TrackType track) async {
    state = track;
    await ref.read(secureStorageProvider).saveActiveTrackType(track.value);
  }
}
