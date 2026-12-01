import '../../../core/exceptions/app_exceptions.dart';
import '../../../core/network/api_response.dart';

class GuardianCommunicationFeedback {
  const GuardianCommunicationFeedback._();

  static String load(Object error) => switch (_status(error)) {
    401 || 403 || 404 || 429 => actionFailure(error),
    _ => 'رابطے کا ڈیٹا لوڈ نہیں ہو سکا۔ کنکشن چیک کریں۔',
  };

  static String actionFailure(Object error) {
    return '';
  }

  static String retryFailure(Object error) => switch (_status(error)) {
    409 =>
      'یہ پیغام دوبارہ بھیجا جا چکا ہے یا حیثیت بدل گئی ہے۔ لاگ ریفریش کریں۔',
    _ => actionFailure(error),
  };

  static String manualShareFailure() =>
      'واٹس ایپ نہیں کھل سکا۔ پیغام نہیں بھیجا گیا؛ اسے کاپی کر کے خود بھیجیں۔';

  static int? _status(Object error) => switch (error) {
    ApiException e => e.statusCode,
    AppException e => e.statusCode,
    _ => null,
  };
}
