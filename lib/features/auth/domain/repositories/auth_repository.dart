import 'package:dartz/dartz.dart';
import 'package:nhost_graphql/features/auth/data/models/auth_response_model.dart';

import '../../../../core/error/failures.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthResponseModel>> signUp({
    required String email,
    required String password,
    required String userName,
  });

  Future<Either<Failure, AuthResponseModel>> login({
    required String email,
    required String password,
  });
}
