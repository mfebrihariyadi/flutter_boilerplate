import 'package:boilerplate/core/constants/api_constant.dart';
import 'package:boilerplate/core/network/dio_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('default baseUrl is the DummyJSON origin', () {
    expect(ApiConstants.baseUrl, 'https://dummyjson.com');
    expect(
      () => DioClient.validateBaseUrl(ApiConstants.baseUrl),
      returnsNormally,
    );
  });

  test('endpoints resolve under the DummyJSON origin', () {
    expect(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.login}').toString(),
      'https://dummyjson.com/auth/login',
    );
  });

  for (final invalid in [
    '',
    'dummyjson.com',
    'ftp://dummyjson.com',
    'https://dummyjson.com/api',
    'https://dummyjson.com?x=1',
    'https://user:pass@dummyjson.com',
  ]) {
    test('rejects invalid baseUrl "$invalid"', () {
      expect(() => DioClient.validateBaseUrl(invalid), throwsArgumentError);
    });
  }
}
