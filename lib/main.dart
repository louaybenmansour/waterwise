import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'data/db/app_database.dart';
import 'data/services/ml_service.dart';
import 'data/services/benchmark_service.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/app_provider.dart';
import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/home_shell.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  await initializeDateFormatting('fr', null);
  await AppDatabase.instance.database;

  final ml = MlService();
  await ml.load();
  final benchmark = BenchmarkService();
  await benchmark.load();

  runApp(
    ProviderScope(
      overrides: [
        mlServiceProvider.overrideWithValue(ml),
        benchmarkServiceProvider.overrideWithValue(benchmark),
      ],
      child: const WaterWiseApp(),
    ),
  );
}

class WaterWiseApp extends ConsumerWidget {
  const WaterWiseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return MaterialApp(
      title: 'WaterWise',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      home: authState.loading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : authState.user == null
              ? const LoginPage()
              : const HomeShell(),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(textScaler: const TextScaler.linear(1.0)),
        child: child!,
      ),
    );
  }
}
