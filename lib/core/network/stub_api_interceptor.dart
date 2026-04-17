import 'package:dio/dio.dart';

class StubApiInterceptor extends Interceptor {
  static const _delay = Duration(milliseconds: 900);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isStubRequest(options)) {
      handler.next(options);
      return;
    }

    await Future<void>.delayed(_delay);

    if (options.path == '/dashboard' && options.method.toUpperCase() == 'GET') {
      final authHeader = (options.headers['Authorization'] ?? '').toString();
      final tokenPreview = authHeader.length > 24
          ? '${authHeader.substring(0, 24)}...'
          : authHeader;

      handler.resolve(
        Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 200,
          data: <String, dynamic>{
            'studentName': 'Иван Петров',
            'group': 'PI-42',
            'completedTasks': 5,
            'totalTasks': 7,
            'notices': <String>[
              'Запрос Dio успешно выполнен',
              'Заголовок Authorization добавлен',
              'Ответ сгенерирован локальной заглушкой',
            ],
            'serverTime': DateTime.now().toIso8601String(),
            'tokenAttached': authHeader.startsWith('Bearer '),
            'tokenPreview': tokenPreview.isEmpty ? 'none' : tokenPreview,
          },
        ),
      );
      return;
    }

    handler.resolve(
      Response<Map<String, dynamic>>(
        requestOptions: options,
        statusCode: 404,
        data: <String, dynamic>{
          'message': 'Заглушечный endpoint не найден: ${options.path}',
        },
      ),
    );
  }

  bool _isStubRequest(RequestOptions options) {
    return options.baseUrl.contains('stub.api.local');
  }
}
