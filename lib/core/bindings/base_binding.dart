import 'package:get/get.dart';

import '../../app/data/datasources/auth_remote_datasource.dart';
import '../../app/data/repositories/auth_repository_impl.dart';
import '../../app/domain/repositories/auth_repository.dart';
import '../../app/domain/usecases/get_current_user_usecase.dart';
import '../../app/domain/usecases/login_usecase.dart';
import '../network/auth_interceptor.dart';
import '../network/dio_client.dart';
import '../services/session_service.dart';

class BaseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => AuthInterceptor(
        Get.find(),
        // Dicari saat dipanggil untuk menghindari dependensi melingkar.
        onUnauthorized: () => Get.find<SessionService>().handleUnauthorized(),
      ),
      fenix: true,
    );
    Get.lazyPut(() => DioClient(Get.find()), fenix: true);
    Get.lazyPut<AuthRemoteDatasource>(
      () => AuthRemoteDatasourceImpl(Get.find<DioClient>().dio),
      fenix: true,
    );
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(Get.find()),
      fenix: true,
    );
    Get.lazyPut(() => LoginUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => GetCurrentUserUseCase(Get.find()), fenix: true);
    if (!Get.isRegistered<SessionService>()) {
      Get.put<SessionService>(
        SessionService(Get.find(), Get.find<GetCurrentUserUseCase>()).init(),
        permanent: true,
      );
    }
  }
}
