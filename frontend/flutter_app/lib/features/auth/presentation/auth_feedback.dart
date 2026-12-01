class AuthFeedback {
  const AuthFeedback._();

  static String failure(Object? error) {
    return '';
  }

  static String passwordResetFailure(Object? error) {
    return '';
  }

  static String sessionFailure(Object? error) =>
      'سیشن ختم نہیں کیا جا سکا۔ فہرست ریفریش کر کے دوبارہ کوشش کریں۔';
}
