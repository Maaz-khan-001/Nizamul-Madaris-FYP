String normalizedStudentName(String name) =>
    name.trim().toLowerCase().split(RegExp(r'\s+')).join(' ');

Set<String> repeatedStudentNames(Iterable<String> names) {
  return {};
}

String fatherSuffix({
  required String fatherName,
  String? gender,
  bool urdu = false,
}) {
  return '';
}

String studentListName({
  required String name,
  required String fatherName,
  required Set<String> repeated,
  String? gender,
  bool urdu = false,
}) {
  return '';
}
