import '../../../core/exceptions/app_exceptions.dart';
import '../../../core/network/api_response.dart';

class LibraryFeedback {
  const LibraryFeedback._();

  static String load(Object? error, {String record = 'library documents'}) =>
      switch (_status(error)) {
        401 => 'لائبریری کے اس حصے کے لیے دوبارہ لاگ اِن کریں۔',
        403 => 'آپ کا اکاؤنٹ لائبریری کے اس حصے تک رسائی نہیں رکھتا۔',
        404 => 'مطلوبہ دستاویز دستیاب نہیں۔ لائبریری ریفریش کریں۔',
        _ => 'لائبریری کا ریکارڈ لوڈ نہیں ہو سکا۔ کنکشن چیک کریں۔',
      };

  static String actionFailure(Object? error) {
    return '';
  }

  static int? _status(Object? error) => switch (error) {
    ApiException e => e.statusCode,
    AppException e => e.statusCode,
    _ => null,
  };
}
