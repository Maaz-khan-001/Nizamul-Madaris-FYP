class UrduFeedback {
  UrduFeedback._();

  static const retry = 'دوبارہ کوشش کریں';
  static const cancel = 'منسوخ کریں';
  static const confirm = 'تصدیق کریں';
  static const close = 'بند کریں';

  static String message(String source, {String type = 'neutral'}) {
    if (_containsUrdu(source)) return source;
    final normalized = source.trim().toLowerCase();
    const exact = <String, String>{
      'email or password is incorrect.': 'ای میل یا پاس ورڈ درست نہیں ہے۔',
      'no internet connection. check your connection.':
          'انٹرنیٹ دستیاب نہیں۔ اپنا کنکشن چیک کریں۔',
      'your account is awaiting admin approval.':
          'آپ کا اکاؤنٹ منتظم کی منظوری کا منتظر ہے۔',
      'please verify your email before logging in.':
          'لاگ اِن سے پہلے اپنی ای میل کی تصدیق کریں۔',
      'your account has been suspended.': 'آپ کا اکاؤنٹ معطل کر دیا گیا ہے۔',
      'google sign-in is not available.':
          'گوگل کے ذریعے لاگ اِن دستیاب نہیں ہے۔',
      'saved successfully.': 'کامیابی سے محفوظ ہو گیا۔',
      'updated successfully.': 'کامیابی سے اپ ڈیٹ ہو گیا۔',
      'deleted successfully.': 'کامیابی سے حذف ہو گیا۔',
    };
    final translated = exact[normalized];
    if (translated != null) return translated;

    return switch (type) {
      'error' => 'عمل مکمل نہیں ہو سکا۔ براہِ کرم دوبارہ کوشش کریں۔',
      _ => source,
    };
  }

  static String action(String source) {
    if (_containsUrdu(source)) return source;
    return switch (source.trim().toLowerCase()) {
      'retry' => retry,
      'cancel' => cancel,
      'confirm' || 'ok' => confirm,
      'close' => close,
      'delete' => 'حذف کریں',
      'continue' => 'جاری رکھیں',
      'verify' => 'تصدیق کریں',
      'view status' => 'حالت دیکھیں',
      _ => source,
    };
  }

  static bool containsUrdu(String value) => _containsUrdu(value);

  static bool _containsUrdu(String value) =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(value);
}
