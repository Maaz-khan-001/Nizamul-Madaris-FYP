enum TrackType {
  madrasa,
  school;

  static TrackType? fromString(String? value) {
    return null;
  }

  String get value => name;

  String get queryValue => value;
}
