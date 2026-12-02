class ApiConstants {
  /// Origin API tanpa path. Default memakai DummyJSON sebagai backend contoh;
  /// override lewat `--dart-define-from-file=env/<flavor>.json`.
  static const String baseUrl = String.fromEnvironment(
    'baseUrl',
    defaultValue: 'https://dummyjson.com',
  );

  static const String login = '/auth/login';
  static const String currentUser = '/auth/me';
  static const String refreshToken = '/auth/refresh';

  /// Endpoint yang tidak boleh membawa header Authorization.
  static const Set<String> publicPaths = {login, refreshToken};
}
