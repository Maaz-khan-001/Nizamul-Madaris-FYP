class ExaminationFeedback {
  const ExaminationFeedback._();

  static ({String title, String subtitle}) load(Object error) {
    throw UnimplementedError();
  }

  static String actionFailure(Object error) {
    return '';
  }

  static String exportFailure(Object error) =>
      'ٹائم ٹیبل برآمد نہیں ہو سکا۔ کوئی فائل نہیں بنی۔';
}
