

import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:nhost_graphql/core/storage/prefs_repository.dart';
import 'package:nhost_graphql/main.dart';
import 'package:nhost_dart/nhost_dart.dart';

class MyAuthStore implements AuthStore{

  final PrefsRepository prefsRepository = GetIt.I<PrefsRepository>();

  final NhostClient client = GetIt.I<NhostClient>();
  @override
  FutureOr<String?> getString(String key) {
    return prefsRepository.auth;
  }

  @override
  FutureOr<void> removeItem(String key) {
    return prefsRepository.removeAuth();
  }

  @override
  FutureOr<void> setString(String key, String value) {
    prefsRepository.setToken(client.auth.accessToken!);
    return prefsRepository.setAuth(value);
  }
}