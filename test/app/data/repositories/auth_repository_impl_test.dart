import 'package:boilerplate/app/data/datasources/auth_remote_datasource.dart';
import 'package:boilerplate/app/data/models/user_model.dart';
import 'package:boilerplate/app/data/repositories/auth_repository_impl.dart';
import 'package:boilerplate/core/constants/api_constant.dart';
import 'package:boilerplate/core/errors/failures.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDatasource extends Mock implements AuthRemoteDatasource {}

void main() {
  late MockDatasource datasource;
  late AuthRepositoryImpl repository;
  final options = RequestOptions(path: ApiConstants.login);

  setUp(() {
    datasource = MockDatasource();
    repository = AuthRepositoryImpl(datasource);
  });

  Failure leftOf(dynamic result) =>
      result.fold((failure) => failure, (_) => fail('expected Left'));

  test('returns user on success', () async {
    final user = UserModel.fromJson({
      'id': 1,
      'username': 'emilys',
      'accessToken': 'synthetic-access',
      'refreshToken': 'synthetic-refresh',
    });
    when(() => datasource.login(any(), any())).thenAnswer((_) async => user);

    final result = await repository.login('emilys', 'secret');

    expect(result.isRight(), isTrue);
  });

  test('maps DummyJSON error body to ApiFailure', () async {
    when(() => datasource.login(any(), any())).thenThrow(
      DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 400,
          data: {'message': 'Invalid credentials'},
        ),
        type: DioExceptionType.badResponse,
      ),
    );

    final failure = leftOf(await repository.login('emilys', 'wrong'));

    expect(failure, isA<ApiFailure>());
    expect(failure.message, 'Invalid credentials');
    expect((failure as ApiFailure).statusCode, 400);
  });

  test('reads field errors, code and Retry-After when present', () async {
    when(() => datasource.login(any(), any())).thenThrow(
      DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 429,
          headers: Headers.fromMap({
            'retry-after': ['60'],
          }),
          data: {
            'message': 'Too many requests',
            'code': 'RATE_LIMITED',
            'errors': {
              'username': ['wajib diisi'],
              'ignored': [1],
            },
          },
        ),
      ),
    );

    final failure = leftOf(await repository.login('', '')) as ApiFailure;

    expect(failure.code, 'RATE_LIMITED');
    expect(failure.retryAfter, '60');
    expect(failure.errors, {
      'username': ['wajib diisi'],
    });
  });

  test('timeouts map to NetworkFailure with isTimeout', () async {
    when(() => datasource.getCurrentUser()).thenThrow(
      DioException(
        requestOptions: options,
        type: DioExceptionType.receiveTimeout,
      ),
    );

    final failure = leftOf(await repository.getCurrentUser());

    expect(failure, isA<NetworkFailure>());
    expect((failure as NetworkFailure).isTimeout, isTrue);
  });

  test('connection errors map to NetworkFailure', () async {
    when(() => datasource.getCurrentUser()).thenThrow(
      DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      ),
    );

    final failure = leftOf(await repository.getCurrentUser());

    expect(failure, isA<NetworkFailure>());
    expect((failure as NetworkFailure).isTimeout, isFalse);
  });

  test('malformed payload maps to InvalidResponseFailure', () async {
    when(() => datasource.getCurrentUser())
        .thenAnswer((_) async => UserModel.fromJson({'id': 'not-an-int'}));

    final failure = leftOf(await repository.getCurrentUser());

    expect(failure, isA<InvalidResponseFailure>());
  });
}
