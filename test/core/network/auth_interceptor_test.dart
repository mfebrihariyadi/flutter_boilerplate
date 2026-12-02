import 'dart:async';

import 'package:boilerplate/core/constants/api_constant.dart';
import 'package:boilerplate/core/network/auth_interceptor.dart';
import 'package:boilerplate/core/services/storage_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockStorage extends Mock implements StorageService {}

class MockDio extends Mock implements Dio {}

class MockRequestHandler extends Mock implements RequestInterceptorHandler {}

class MockErrorHandler extends Mock implements ErrorInterceptorHandler {}

void main() {
  late MockStorage storage;
  late MockDio retryClient;
  late AuthInterceptor interceptor;
  String? accessToken;
  String? refreshToken;
  var invalidations = 0;

  setUpAll(() {
    registerFallbackValue(RequestOptions());
    registerFallbackValue(DioException(requestOptions: RequestOptions()));
    registerFallbackValue(Response<dynamic>(requestOptions: RequestOptions()));
  });

  setUp(() {
    storage = MockStorage();
    retryClient = MockDio();
    accessToken = 'synthetic-access';
    refreshToken = 'synthetic-refresh';
    invalidations = 0;
    when(() => storage.getAccessToken()).thenAnswer((_) => accessToken);
    when(() => storage.getRefreshToken()).thenAnswer((_) => refreshToken);
    when(
      () => storage.saveAuthTokens(
        accessToken: any(named: 'accessToken'),
        refreshToken: any(named: 'refreshToken'),
      ),
    ).thenAnswer((invocation) async {
      accessToken = invocation.namedArguments[#accessToken] as String?;
      refreshToken = invocation.namedArguments[#refreshToken] as String?;
    });
    interceptor = AuthInterceptor(
      storage,
      retryClient: retryClient,
      onUnauthorized: () async {
        invalidations++;
        accessToken = null;
        refreshToken = null;
      },
    );
  });

  RequestOptions request(String path, {String? bearer}) => RequestOptions(
    baseUrl: 'https://dummyjson.com',
    path: path,
    headers: <String, dynamic>{
      if (bearer != null) 'Authorization': 'Bearer $bearer',
    },
  );

  DioException unauthorized(RequestOptions options) => DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: 401),
    type: DioExceptionType.badResponse,
  );

  void stubRefreshSuccess() {
    when(
      () => retryClient.post<dynamic>(
        ApiConstants.refreshToken,
        data: any(named: 'data'),
      ),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: ApiConstants.refreshToken),
        statusCode: 200,
        data: {'accessToken': 'new-access', 'refreshToken': 'new-refresh'},
      ),
    );
  }

  void stubRetrySuccess() {
    when(() => retryClient.fetch<dynamic>(any())).thenAnswer(
      (invocation) async => Response(
        requestOptions: invocation.positionalArguments.first as RequestOptions,
        statusCode: 200,
        data: {'id': 1},
      ),
    );
  }

  group('onRequest', () {
    test('attaches current bearer token to protected endpoints', () {
      final options = request(ApiConstants.currentUser);
      final handler = MockRequestHandler();
      interceptor.onRequest(options, handler);
      expect(options.headers['Authorization'], 'Bearer synthetic-access');
      verify(() => handler.next(options)).called(1);
    });

    test('strips stale Authorization of any casing on public endpoints', () {
      final options = request(ApiConstants.login)
        ..headers['authorization'] = 'Bearer old';
      interceptor.onRequest(options, MockRequestHandler());
      expect(
        options.headers.keys.any((k) => k.toLowerCase() == 'authorization'),
        isFalse,
      );
    });
  });

  group('onError', () {
    test('passes through non-401 errors untouched', () async {
      final options = request(ApiConstants.currentUser);
      final error = DioException(
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: 500),
      );
      final handler = MockErrorHandler();
      await interceptor.onError(error, handler);
      verify(() => handler.next(error)).called(1);
      verifyNever(() => retryClient.post<dynamic>(any()));
    });

    test('refreshes via DummyJSON /auth/refresh and retries request', () async {
      stubRefreshSuccess();
      stubRetrySuccess();
      final options = request(
        ApiConstants.currentUser,
        bearer: 'synthetic-access',
      );
      final handler = MockErrorHandler();

      await interceptor.onError(unauthorized(options), handler);

      final payload =
          verify(
                () => retryClient.post<dynamic>(
                  ApiConstants.refreshToken,
                  data: captureAny(named: 'data'),
                ),
              ).captured.single
              as Map;
      expect(payload['refreshToken'], 'synthetic-refresh');
      expect(accessToken, 'new-access');
      expect(refreshToken, 'new-refresh');
      expect(options.headers['Authorization'], 'Bearer new-access');
      verify(() => handler.resolve(any())).called(1);
      expect(invalidations, 0);
    });

    test('concurrent 401s share a single refresh', () async {
      final completer = Completer<Response<dynamic>>();
      when(
        () => retryClient.post<dynamic>(
          ApiConstants.refreshToken,
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) => completer.future);
      stubRetrySuccess();

      final first = interceptor.onError(
        unauthorized(
          request(ApiConstants.currentUser, bearer: 'synthetic-access'),
        ),
        MockErrorHandler(),
      );
      final second = interceptor.onError(
        unauthorized(
          request(ApiConstants.currentUser, bearer: 'synthetic-access'),
        ),
        MockErrorHandler(),
      );
      completer.complete(
        Response(
          requestOptions: RequestOptions(),
          statusCode: 200,
          data: {'accessToken': 'new-access', 'refreshToken': 'new-refresh'},
        ),
      );
      await Future.wait([first, second]);

      verify(
        () => retryClient.post<dynamic>(
          ApiConstants.refreshToken,
          data: any(named: 'data'),
        ),
      ).called(1);
      verify(() => retryClient.fetch<dynamic>(any())).called(2);
    });

    test('failed refresh invalidates the session once', () async {
      when(
        () => retryClient.post<dynamic>(
          ApiConstants.refreshToken,
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiConstants.refreshToken),
          response: Response(requestOptions: RequestOptions(), statusCode: 401),
        ),
      );
      final error = unauthorized(
        request(ApiConstants.currentUser, bearer: 'synthetic-access'),
      );
      final handler = MockErrorHandler();

      await interceptor.onError(error, handler);

      expect(invalidations, 1);
      verify(() => handler.next(error)).called(1);
      verifyNever(() => retryClient.fetch<dynamic>(any()));
    });

    test('401 carrying an older token retries without refreshing', () async {
      stubRetrySuccess();
      final options = request(ApiConstants.currentUser, bearer: 'older-token');
      final handler = MockErrorHandler();

      await interceptor.onError(unauthorized(options), handler);

      verifyNever(
        () => retryClient.post<dynamic>(any(), data: any(named: 'data')),
      );
      expect(options.headers['Authorization'], 'Bearer synthetic-access');
      verify(() => handler.resolve(any())).called(1);
    });

    test('late 401 after logout does not invalidate again', () async {
      accessToken = null;
      final error = unauthorized(
        request(ApiConstants.currentUser, bearer: 'synthetic-access'),
      );
      final handler = MockErrorHandler();
      await interceptor.onError(error, handler);
      expect(invalidations, 0);
      verify(() => handler.next(error)).called(1);
    });

    test('a retried request is not refreshed twice', () async {
      final options = request(
        ApiConstants.currentUser,
        bearer: 'synthetic-access',
      )..extra['retriedAfterUnauthorized'] = true;
      final error = unauthorized(options);
      final handler = MockErrorHandler();
      await interceptor.onError(error, handler);
      verify(() => handler.next(error)).called(1);
      verifyNever(
        () => retryClient.post<dynamic>(any(), data: any(named: 'data')),
      );
    });
  });
}
