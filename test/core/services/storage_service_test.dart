import 'package:boilerplate/app/domain/entities/user_entity.dart';
import 'package:boilerplate/core/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mocktail/mocktail.dart';

class MockBox extends Mock implements GetStorage {}

void main() {
  final user = UserEntity(
    id: 1,
    username: 'emilys',
    email: 'synthetic@example.com',
    firstName: 'Synthetic',
    lastName: 'User',
    gender: 'female',
    image: '',
    accessToken: 'synthetic-access',
    refreshToken: 'synthetic-refresh',
  );
  late MockBox box;
  late StorageService storage;
  late Map<String, dynamic> values;

  setUp(() async {
    values = {'unrelated': 'preserve'};
    box = MockBox();
    when(
      () => box.read<dynamic>(any()),
    ).thenAnswer((invocation) => values[invocation.positionalArguments.first]);
    when(() => box.write(any(), any())).thenAnswer((invocation) async {
      values[invocation.positionalArguments[0] as String] =
          invocation.positionalArguments[1];
    });
    when(() => box.remove(any())).thenAnswer((invocation) async {
      values.remove(invocation.positionalArguments.first);
    });
    storage = StorageService(storage: box);
    await storage.init();
  });

  test('saveSession stores tokens separately from the profile', () async {
    await storage.saveSession(user);

    expect(storage.getAccessToken(), 'synthetic-access');
    expect(storage.getRefreshToken(), 'synthetic-refresh');
    expect(storage.hasAuthSession(), isTrue);
    final storedUser = values['CURRENT_USER'] as Map;
    expect(storedUser.containsKey('accessToken'), isFalse);
    expect(storedUser.containsKey('refreshToken'), isFalse);
    expect(storage.getCurrentUser()?.username, 'emilys');
  });

  test('saveSession rolls back when a write fails', () async {
    when(() => box.write('ACCESS_TOKEN', any()))
        .thenThrow(Exception('disk full'));

    await expectLater(storage.saveSession(user), throwsException);

    expect(values.containsKey('CURRENT_USER'), isFalse);
    expect(values['unrelated'], 'preserve');
  });

  test('saveSession rejects a login response without access token', () async {
    final noToken = UserEntity(
      id: 1,
      username: 'emilys',
      email: '',
      firstName: '',
      lastName: '',
      gender: '',
      image: '',
    );
    expect(() => storage.saveSession(noToken), throwsArgumentError);
  });

  test('init scrubs tokens left inside an old stored profile', () async {
    values['CURRENT_USER'] = {
      'id': 1,
      'username': 'emilys',
      'accessToken': 'old-access',
      'refreshToken': 'old-refresh',
    };
    await StorageService(storage: box).init();
    final stored = values['CURRENT_USER'] as Map;
    expect(stored.containsKey('accessToken'), isFalse);
    expect(stored.containsKey('refreshToken'), isFalse);
    expect(stored['username'], 'emilys');
  });

  test('corrupt profile or non-string token read as missing', () {
    values['CURRENT_USER'] = {'id': 'not-an-int'};
    values['ACCESS_TOKEN'] = 42;
    expect(storage.getCurrentUser(), isNull);
    expect(storage.getAccessToken(), isNull);
    expect(storage.hasAuthSession(), isFalse);
  });

  test('clearSession removes auth data only', () async {
    await storage.saveSession(user);
    await storage.clearSession();
    expect(values.keys, ['unrelated']);
  });
}
