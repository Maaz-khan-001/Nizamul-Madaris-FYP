import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSecureStorage {
  AppSecureStorage()
    : _storage = const FlutterSecureStorage(
        aOptions: AndroidOptions(),
        iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
        webOptions: WebOptions(
          dbName: 'NizamUlMadarisSecureStorage',
          publicKey: 'NizamUlMadarisSecureStorage',
        ),
      );

  final FlutterSecureStorage _storage;
  SharedPreferences? _webPrefs;
  String? _transientAccessToken;
  String? _transientRefreshToken;
  int _sessionGeneration = 0;

  int get sessionGeneration => _sessionGeneration;

  Future<void> _queueSessionWrite(Future<void> Function() write) {
    return Future<void>.value();
  }

  Future<void> writeForSession(int generation, Future<void> Function() write) =>
      _queueSessionWrite(() async {
        if (generation == _sessionGeneration) await write();
      });

  Future<SharedPreferences> get _prefs async {
    _webPrefs ??= await SharedPreferences.getInstance();
    return _webPrefs!;
  }

  Future<String?> _read(String key) async {
    return null;
  }

  Future<void> _write(String key, String value) async {
    if (kIsWeb) {
      await (await _prefs).setString(key, value);
      return;
    }
    await _storage.write(key: key, value: value);
  }

  Future<void> _delete(String key) async {
    if (kIsWeb) {
      await (await _prefs).remove(key);
      return;
    }
    await _storage.delete(key: key);
  }

  static const _kAccessToken = 'access_token';
  static const _kRefreshToken = 'refresh_token';
  static const _kUserId = 'user_id';
  static const _kUserEmail = 'user_email';
  static const _kAccountType = 'account_type';
  static const _kUserStatus = 'user_status';
  static const _kTenantId = 'tenant_id';
  static const _kTenantRole = 'tenant_role';
  static const _kIsInstitutionOwner = 'is_institution_owner';
  static const _kReauthToken = 'reauth_token';
  static const _kActiveTrackType = 'active_track_type';
  static const _kIsHybridTenant = 'is_hybrid_tenant';
  static const _kPanelMode = 'panel_mode';
  static const _kPersistSession = 'persist_session';

  Future<String?> getAccessToken() async {
    if (!await shouldRestoreSession()) return _transientAccessToken;
    return _read(_kAccessToken);
  }

  Future<void> saveAccessToken(String token) async {
    if (!await shouldRestoreSession()) {
      _transientAccessToken = token;
      return;
    }
    await _write(_kAccessToken, token);
  }

  Future<String?> getRefreshToken() async {
    if (!await shouldRestoreSession()) return _transientRefreshToken;
    return _read(_kRefreshToken);
  }

  Future<void> saveRefreshToken(String token) async {
    if (!await shouldRestoreSession()) {
      _transientRefreshToken = token;
      return;
    }
    await _write(_kRefreshToken, token);
  }

  Future<String?> getUserId() => _read(_kUserId);
  Future<void> saveUserId(String id) => _write(_kUserId, id);

  Future<String?> getUserEmail() => _read(_kUserEmail);
  Future<void> saveUserEmail(String email) => _write(_kUserEmail, email);

  Future<String?> getAccountType() => _read(_kAccountType);
  Future<void> saveAccountType(String type) => _write(_kAccountType, type);

  Future<String?> getUserStatus() => _read(_kUserStatus);
  Future<void> saveUserStatus(String status) => _write(_kUserStatus, status);

  Future<String?> getTenantId() => _read(_kTenantId);
  Future<void> saveTenantId(String id) => _write(_kTenantId, id);
  Future<void> clearTenantContext() async {
    await _delete(_kTenantId);
    await _delete(_kTenantRole);
    await _delete(_kIsInstitutionOwner);
  }

  Future<String?> getTenantRole() => _read(_kTenantRole);
  Future<void> saveTenantRole(String role) => _write(_kTenantRole, role);

  Future<bool> getIsInstitutionOwner() async {
    final v = await _read(_kIsInstitutionOwner);
    return v == 'true';
  }

  Future<void> saveIsInstitutionOwner(bool value) =>
      _write(_kIsInstitutionOwner, value.toString());

  Future<String?> getReauthToken() => _read(_kReauthToken);
  Future<void> saveReauthToken(String token) => _write(_kReauthToken, token);
  Future<void> clearReauthToken() => _delete(_kReauthToken);

  Future<String?> getActiveTrackType() => _read(_kActiveTrackType);
  Future<void> saveActiveTrackType(String trackType) =>
      _write(_kActiveTrackType, trackType);

  Future<bool> getIsHybridTenant() async {
    final v = await _read(_kIsHybridTenant);
    return v == 'true';
  }

  Future<void> saveIsHybridTenant(bool value) =>
      _write(_kIsHybridTenant, value.toString());

  Future<String?> getPanelMode() => _read(_kPanelMode);
  Future<void> savePanelMode(String mode) => _write(_kPanelMode, mode);

  Future<void> saveSessionPersistence(bool persist) async {
    if (persist) {
      _transientAccessToken = null;
      _transientRefreshToken = null;
    }
    await _write(_kPersistSession, persist.toString());
  }

  Future<bool> shouldRestoreSession() async =>
      (await _read(_kPersistSession)) != 'false';

  Future<bool> hasSession() async {
    return false;
  }

  Future<void> clearAuth() {
    ++_sessionGeneration;
    return _queueSessionWrite(_clearAuth);
  }

  Future<void> _clearAuth() async {}
}
