import 'package:nhost_graphql/core/storage/prefs_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../common/constant/configuration/prefs_key.dart';

class PrefsRepositoryImpl extends PrefsRepository {
  PrefsRepositoryImpl(this._preferences);

  final SharedPreferences _preferences;

  @override
  String? get token => _preferences.getString(PrefsKey.token);

  @override
  Future<bool> setToken(String token) =>
      _preferences.setString(PrefsKey.token, token);

  @override
  Future<bool> clearUser() async {
    return _preferences.clear();
  }

  @override
  Future<bool> removeToken() => _preferences.remove(PrefsKey.token);

  @override
  String? get email => _preferences.getString(PrefsKey.email);

  @override
  Future<bool> setEmail(String email) =>
      _preferences.setString(PrefsKey.email, email);

  @override
  List<String>? get roles => _preferences.getStringList(PrefsKey.role);

  @override
  Future<bool> addRole(String role) => _preferences.setStringList(
    PrefsKey.role,
    [role, ..._preferences.getStringList(PrefsKey.role) ?? []],
  );

  @override
  Future<bool> setUserId(String userId) =>
      _preferences.setString(PrefsKey.userId, userId);

  @override
  String? get userId => _preferences.getString(PrefsKey.userId);

  @override
  String? get auth => _preferences.getString(PrefsKey.auth);

  @override
  Future<void> removeAuth() => _preferences.remove(PrefsKey.auth);

  @override
  Future<void> setAuth(String auth) => _preferences.setString(PrefsKey.auth, auth);
}
