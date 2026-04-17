import 'package:flutter/material.dart';

import 'core/di/service_locator.dart';
import 'features/home/data/fake_network_repository.dart';
import 'features/home/domain/dashboard_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Демо сети с заглушкой',
      locale: const Locale('ru', 'RU'),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const NetworkDemoPage(),
    );
  }
}

class NetworkDemoPage extends StatefulWidget {
  const NetworkDemoPage({super.key});

  @override
  State<NetworkDemoPage> createState() => _NetworkDemoPageState();
}

class _NetworkDemoPageState extends State<NetworkDemoPage> {
  final FakeNetworkRepository _repository = getIt<FakeNetworkRepository>();

  bool _isLoading = false;
  DashboardData? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _repository.fetchDashboard();
      if (!mounted) {
        return;
      }
      setState(() {
        _data = result;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = 'Ошибка запроса: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Dio + Интерсепторы + get_it')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Этот экран имитирует сетевые запросы и возвращает данные-заглушки через Dio.',
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _loadData,
              icon: const Icon(Icons.cloud_download_outlined),
              label: const Text('Загрузить ответ-заглушку'),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const _StateBox(
                title: 'Загрузка...',
                subtitle: 'Отправляем запрос через интерсепторы Dio',
              ),
            if (_error != null) _StateBox(title: 'Ошибка', subtitle: _error!),
            if (_data != null) _DashboardCard(data: _data!),
          ],
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Студент: ${data.studentName}', style: textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('Группа: ${data.group}', style: textTheme.bodyMedium),
            const Divider(height: 24),
            Text('Выполнено задач: ${data.completedTasks}/${data.totalTasks}'),
            const SizedBox(height: 4),
            Text('Токен добавлен: ${data.tokenAttached ? 'да' : 'нет'}'),
            const SizedBox(height: 4),
            Text('Превью токена: ${data.tokenPreview}'),
            const SizedBox(height: 4),
            Text('Время сервера: ${data.serverTime.toLocal()}'),
            const SizedBox(height: 16),
            Text('Заметки:', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final notice in data.notices) Text('- $notice'),
          ],
        ),
      ),
    );
  }
}

class _StateBox extends StatelessWidget {
  const _StateBox({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(subtitle),
          ],
        ),
      ),
    );
  }
}
