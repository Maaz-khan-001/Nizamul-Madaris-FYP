import '../enums/track_type.dart';

class TrackTypeParams {
  TrackTypeParams._();

  static Map<String, dynamic> withTrack({
    required Map<String, dynamic> base,
    TrackType? trackType,
    required bool isHybridTenant,
  }) {
    if (!isHybridTenant || trackType == null) return base;
    return {...base, 'track_type': trackType.queryValue};
  }

  static Map<String, dynamic> requireTrack({
    required Map<String, dynamic> base,
    TrackType? trackType,
    required bool isHybridTenant,
  }) {
    return {};
  }
}
