import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/errors/failures.dart';
import '../../../core/logger/app_logger.dart';
import '../../domain/entities/auth_tokens_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;

  AuthRepositoryImpl(this.remoteDatasource);

  @override
  Future<Either<Failure, UserEntity>> login(String username, String password) =>
      _execute('login', () => remoteDatasource.login(username, password));

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() =>
      _execute('getCurrentUser', remoteDatasource.getCurrentUser);

  @override
  Future<Either<Failure, AuthTokensEntity>> refreshToken({
    String? refreshToken,
    int? expiresInMins,
  }) => _execute(
    'refreshToken',
    () => remoteDatasource.refreshToken(
      refreshToken: refreshToken,
      expiresInMins: expiresInMins,
    ),
  );

  Future<Either<Failure, T>> _execute<T>(
    String operation,
    Future<T> Function() call,
  ) async {
    try {
      return Right(await call());
    } on DioException catch (exception) {
      final failure = mapDioFailure(exception);
      AppLogger.w(
        'Repository operation failed',
        tag: 'AuthRepository',
        data: {
          'operation': operation,
          'failureType': failure.runtimeType.toString(),
          'statusCode': exception.response?.statusCode,
        },
      );
      return Left(failure);
    } on FormatException {
      return Left(InvalidResponseFailure());
    } on TypeError {
      return Left(InvalidResponseFailure());
    } catch (error, stackTrace) {
      AppLogger.e(
        'Repository operation failed unexpectedly',
        tag: 'AuthRepository',
        error: error,
        stackTrace: stackTrace,
        data: {'operation': operation},
      );
      return Left(UnknownFailure('Terjadi kesalahan. Silakan coba lagi.'));
    }
  }

  /// Memetakan error Dio ke [Failure]. Format error DummyJSON:
  /// `{"message": "..."}`; field `code` dan `errors` dibaca bila ada.
  static Failure mapDioFailure(DioException exception) {
    if (exception.error is FormatException) return InvalidResponseFailure();

    final response = exception.response;
    if (response != null) {
      final data = response.data;
      final errors = <String, List<String>>{};
      if (data is Map && data['errors'] is Map) {
        for (final entry in (data['errors'] as Map).entries) {
          final value = entry.value;
          if (entry.key is String &&
              value is List &&
              value.every((item) => item is String)) {
            errors[entry.key as String] = List<String>.unmodifiable(value);
          }
        }
      }
      return ApiFailure(
        message: data is Map && data['message'] is String
            ? data['message'] as String
            : 'Terjadi kesalahan pada server.',
        code: data is Map && data['code'] is String
            ? data['code'] as String
            : null,
        statusCode: response.statusCode,
        errors: Map.unmodifiable(errors),
        retryAfter: response.headers.value('retry-after'),
      );
    }

    final isTimeout =
        exception.type == DioExceptionType.connectionTimeout ||
        exception.type == DioExceptionType.sendTimeout ||
        exception.type == DioExceptionType.receiveTimeout;
    if (isTimeout || exception.type == DioExceptionType.connectionError) {
      return NetworkFailure(
        isTimeout
            ? 'Koneksi ke server melewati batas waktu.'
            : 'Tidak dapat terhubung ke server.',
        isTimeout,
      );
    }

    return UnknownFailure(
      'Permintaan tidak dapat diselesaikan. Silakan coba lagi.',
    );
  }
}
