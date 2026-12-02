import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../entities/auth_tokens_entity.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(String username, String password);
  Future<Either<Failure, UserEntity>> getCurrentUser();
  Future<Either<Failure, AuthTokensEntity>> refreshToken({
    String? refreshToken,
    int? expiresInMins,
  });
}
