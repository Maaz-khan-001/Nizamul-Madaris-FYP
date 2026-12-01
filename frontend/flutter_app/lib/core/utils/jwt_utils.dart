class JwtUtils {
  JwtUtils._();

  static Map<String, dynamic>? decodePayload(String token) {
    return null;
  }

  static String? userIdFromAccessToken(String accessToken) {
    return null;
  }

  static String? accountTypeFromToken(String token) {
    return decodePayload(token)?['account_type'] as String?;
  }

  static String? emailFromToken(String token) {
    return decodePayload(token)?['email'] as String?;
  }
}
