import 'dart:developer';

import 'package:get_it/get_it.dart';
import 'package:nhost_graphql/core/storage/prefs_repository.dart';
import 'package:nhost_graphql/features/auth/data/models/auth_response_model.dart';
import 'package:injectable/injectable.dart';
import 'package:nhost_dart/nhost_dart.dart';



@injectable
class AuthRemoteDataSource {

  final NhostClient client;

  AuthRemoteDataSource({required this.client});

  final PrefsRepository prefsRepository = GetIt.I<PrefsRepository>();

  Future<AuthResponseModel> login(String email, String password) async {

    var response =  await client.auth.signInEmailPassword(
      email: email,
      password: password,
    );

    if(response.user != null) {
      prefsRepository.setEmail(response.session!.user!.email!);
      prefsRepository.setUserId(response.session!.user!.id);
      prefsRepository.setToken(response.session!.accessToken!);
      for (var role in response.session!.user!.roles) {
        prefsRepository.addRole(role);
      }
    }

    return AuthResponseModel(
      token: client.auth.accessToken,
        user: User(
          id: response.user!.id,
          email: response.user!.email,
          username: response.user!.displayName,
        )
    );
  }

  Future<AuthResponseModel> signup({
    required String email,
    required String password,
    required String userName,
  }) async {
    var response =  await client.auth.signUp(
      email: email,
      password: password,
      displayName: userName,
    );

    if(response.user != null) {
      prefsRepository.setEmail(response.session!.user!.email!);
      prefsRepository.setUserId(response.session!.user!.id);
      prefsRepository.setToken(response.session!.accessToken!);
      for (var role in response.session!.user!.roles) {
        prefsRepository.addRole(role);
      }
    }
    return AuthResponseModel(
        token: client.auth.accessToken,
      user: User(
        id: response.user!.id,
        email: response.user!.email,
        username: response.user!.displayName,
      )
    );
  }
}
