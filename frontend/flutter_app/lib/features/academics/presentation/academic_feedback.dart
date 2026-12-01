class AcademicFeedback {
  const AcademicFeedback._();

  static String load(Object? error, {String record = 'academic data'}) {
    return '';
  }

  static String actionFailure(Object? error) {
    return '';
  }

  static String exportFailure(Object? error, {String format = 'file'}) =>
      'No completed file was generated. The $format export failed · برآمدی فائل نہیں بن سکی۔ کوئی مکمل فائل محفوظ نہیں ہوئی۔';
}
