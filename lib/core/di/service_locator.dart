import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../../features/home/data/fake_network_repository.dart';
import '../network/auth_interceptor.dart';
import '../network/stub_api_interceptor.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  if (getIt.isRegistered<Dio>()) {
    return;
  }

  const demoToken = 'student-demo-token-123';

  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://stub.api.local',
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
      sendTimeout: const Duration(seconds: 5),
      headers: const <String, dynamic>{'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.addAll(<Interceptor>[
    AuthInterceptor(() => demoToken),
    PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseHeader: false,
      responseBody: true,
      error: true,
      compact: true,
      maxWidth: 120,
    ),
    StubApiInterceptor(),
  ]);

  getIt.registerSingleton<Dio>(dio);
  getIt.registerLazySingleton<FakeNetworkRepository>(
    () => FakeNetworkRepository(getIt<Dio>()),
  );
}
