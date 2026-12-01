class NotificationEventFeedback {
  const NotificationEventFeedback._();

  static ({String title, String subtitle}) load(
    Object error, {
    required String resourceEn,
    required String resourceUr,
  }) {
    throw UnimplementedError();
  }

  static String actionFailure(Object error, {required String actionUr}) {
    return '';
  }
}
