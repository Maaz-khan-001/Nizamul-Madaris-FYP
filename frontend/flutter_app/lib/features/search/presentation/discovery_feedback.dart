class DiscoveryFeedback {
  const DiscoveryFeedback._();

  static String load(Object? error, {String record = 'madrasas'}) {
    return '';
  }

  static String favouriteFailure({required bool adding}) => adding
      ? 'مدرسہ پسندیدہ فہرست میں شامل نہیں ہوا۔ دوبارہ کوشش کریں۔'
      : 'مدرسہ پسندیدہ فہرست سے نہیں ہٹا۔ فہرست بحال کر دی گئی ہے۔';

  static String contactFailure() =>
      'رابطے کا لنک نہیں کھل سکا۔ شائع شدہ معلومات چیک کریں یا خود کاپی کریں۔';
}
