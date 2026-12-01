class AdminFeedback {
  const AdminFeedback._();

  static ({String title, String subtitle}) load(
    Object error, {
    required String resourceEn,
    required String resourceUr,
  }) {
    throw UnimplementedError();
  }

  static String actionFailure(
    Object error, {
    required String actionUr,
    String actionEn = 'this action',
  }) {
    return '';
  }
}
