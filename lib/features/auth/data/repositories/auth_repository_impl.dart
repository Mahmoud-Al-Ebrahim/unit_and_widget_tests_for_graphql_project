import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:nhost_graphql/features/auth/data/models/auth_response_model.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/repositories/auth_repository.dart';
import '../sources/auth_remote_datasource.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl extends AuthRepository {
  final AuthRemoteDataSource authRemoteDataSource;

  AuthRepositoryImpl(this.authRemoteDataSource);

  @override
  Future<Either<Failure, AuthResponseModel>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await authRemoteDataSource.login(email, password);
      return Right(response);
    }catch(e){
      log(e.toString());
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthResponseModel>> signUp({required String email, required String password, required String userName}) async {
    try {
      final response = await authRemoteDataSource.signup(
        email: email,
        password: password,
        userName: userName,
      );
      return Right(response);
    }catch(e){
      log(e.toString());
      return Left(OperationFailedFailure(message: e.toString()));
    }

  }

}
