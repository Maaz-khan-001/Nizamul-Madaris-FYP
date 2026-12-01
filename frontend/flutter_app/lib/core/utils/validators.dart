class AppValidators {
  AppValidators._();

  static String? email(String? value) {
    return null;
  }

  static String? password(String? value) {
    return null;
  }

  static bool _isCommonPassword(String value) {
    return false;
  }

  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return pakistanPhone(value);
  }

  static String? pakistanPhone(String? value) {
    return null;
  }

  static String? optionalPakistanPhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return pakistanPhone(value);
  }

  static String? optionalEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final re = RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');
    if (!re.hasMatch(value.trim())) return 'درست ای میل ایڈریس درج کریں';
    return null;
  }

  static String? optionalInstitutionName(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return institutionName(value);
  }

  static String? optionalPersonName(
    String? value, {
    String fieldName = 'Full name',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return personName(value, fieldName: fieldName);
  }

  static String? optionalMinLength(
    String? value,
    int min, {
    String? fieldName,
  }) {
    if (value == null || value.trim().isEmpty) return null;
    if (value.trim().length < min) return 'Minimum $min characters required';
    return null;
  }

  static String? optionalFoundingYear(int? year) {
    if (year == null) return null;
    return foundingYear('$year');
  }

  static String? institutionName(String? value) {
    return null;
  }

  static String? foundingYear(String? value) {
    return null;
  }

  static String? requiredPhone(String? value, {String fieldName = 'Phone'}) {
    if (value == null || value.trim().isEmpty) {
      return 'فون نمبر درج کرنا ضروری ہے';
    }
    return pakistanPhone(value);
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'پاس ورڈ کی تصدیق کریں';
    if (value != password) return 'دونوں پاس ورڈ ایک جیسے نہیں ہیں';
    return null;
  }

  static bool passwordHasMinLength(String? value) => (value?.length ?? 0) >= 8;

  static bool passwordHasUppercase(String? value) =>
      value != null && RegExp(r'[A-Z]').hasMatch(value);

  static bool passwordHasNumber(String? value) =>
      value != null && RegExp(r'[0-9]').hasMatch(value);

  static bool passwordMeetsAllRules(String? value) =>
      passwordHasMinLength(value) &&
      passwordHasUppercase(value) &&
      passwordHasNumber(value) &&
      value != null &&
      !_isCommonPassword(value);

  static String? minLength(String? value, int min, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    if (value.trim().length < min) return 'Minimum $min characters required';
    return null;
  }

  static String? personName(String? value, {String fieldName = 'Full name'}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '$fieldName is required';
    if (trimmed.length < 3) return 'Minimum 3 characters required';
    if (trimmed.length > 80) return 'Maximum 80 characters allowed';
    return null;
  }

  static String? optionalLocalCode(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > 30) return 'Maximum 30 characters allowed';
    return null;
  }

  static String? cnicOrBform(String? value, {bool required = false}) {
    return null;
  }

  static String? homeAddress(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Home address is required';
    if (trimmed.length < 10) return 'Minimum 10 characters required';
    return null;
  }

  static String? dateOfBirth(DateTime? value) {
    return null;
  }

  static String? admissionDate(DateTime? value) {
    return null;
  }

  static String? joiningDate(DateTime? value) {
    return null;
  }
}
