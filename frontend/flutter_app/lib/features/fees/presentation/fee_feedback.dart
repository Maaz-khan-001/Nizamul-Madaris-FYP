import '../../../core/exceptions/app_exceptions.dart';
import '../../../core/network/api_response.dart';

class FeeFeedback {
  const FeeFeedback._();

  static ({String title, String subtitle}) load(Object error) {
    throw UnimplementedError();
  }

  static String actionFailure(Object error) {
    return '';
  }

  static String exportFailure(Object error) {
    final status = _status(error);
    if (status == 401 || status == 403 || status == 429) {
      return actionFailure(error);
    }
    return 'فیس رپورٹ نہیں بن سکی۔ کوئی فائل محفوظ نہیں ہوئی۔ دوبارہ کوشش کریں۔';
  }

  static int? _status(Object error) => switch (error) {
    ApiException e => e.statusCode,
    AppException e => e.statusCode,
    _ => null,
  };
}
