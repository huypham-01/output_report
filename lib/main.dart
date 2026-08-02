import 'dart:io';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:output_report/presentation/home/screens/home_screen.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/api_client.dart';
import 'core/network/auth_interceptor.dart';
import 'core/storage/shared_prefs_service.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/datasources/work_order_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/work_order_repository_impl.dart';
import 'domain/usecases/login_usecase.dart';
import 'domain/usecases/check_auth_usecase.dart';
import 'domain/usecases/logout_usecase.dart';
import 'domain/usecases/get_work_orders_usecase.dart';
import 'presentation/auth/providers/login_provider.dart';
import 'presentation/auth/screens/login_screen.dart';
import 'presentation/auth/screens/splash_screen.dart';
import 'presentation/production_report/providers/work_order_provider.dart';
import 'presentation/production_report/providers/production_report_provider.dart';
import 'presentation/production_report/screens/production_report_screen.dart';
import 'data/datasources/report_remote_datasource.dart';
import 'data/repositories/report_repository_impl.dart';
import 'domain/usecases/submit_report_usecase.dart';
import 'domain/usecases/get_report_history_usecase.dart';
import 'presentation/report_history/providers/report_history_provider.dart';
import 'presentation/report_history/screens/report_history_screen.dart';
import 'presentation/completed_production/screens/completed_production_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Setup SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final sharedPrefsService = SharedPrefsService(prefs);

  // Setup Dio
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://192.168.110.2/web_develop/report/backend/',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  // Allow connecting to development server with self-signed/invalid certs in debug builds only
  void _setupDioAcceptBadCerts(Dio dio) {
    // Do NOT enable in release builds
    if (kReleaseMode) return;

    try {
      (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
          (HttpClient client) {
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) {
          // Only accept the dev IP to reduce risk
          if (host == '192.168.110.2') return true;
          return false;
        };
        return client;
      };
    } catch (e) {
      // If the adapter is not the expected type, ignore — Dio may use a different adapter on some platforms
    }
  }

  _setupDioAcceptBadCerts(dio);

  // Setup Core
  final apiClient = ApiClient(dio);

  // Gắn interceptor tự động thêm Bearer token vào mọi request
  dio.interceptors.add(AuthInterceptor(sharedPrefsService));

  // Setup Auth Dependencies
  final authRemoteDatasource = AuthRemoteDatasourceImpl(dio);
  final authRepository = AuthRepositoryImpl(
    authRemoteDatasource,
    sharedPrefsService,
  );
  final loginUseCase = LoginUseCase(authRepository);
  final checkAuthUseCase = CheckAuthUseCase(authRepository);
  final logoutUseCase = LogoutUseCase(authRepository);

  // Setup WorkOrder Dependencies
  final workOrderDatasource = WorkOrderRemoteDatasourceImpl(apiClient);
  final workOrderRepository = WorkOrderRepositoryImpl(workOrderDatasource);
  final getWorkOrdersUseCase = GetWorkOrdersUseCase(workOrderRepository);

  // Setup Report Dependencies
  final reportDatasource = ReportRemoteDatasourceImpl(apiClient);
  final reportRepository = ReportRepositoryImpl(reportDatasource);
  final submitReportUseCase = SubmitReportUseCase(reportRepository);
  final getReportHistoryUseCase = GetReportHistoryUseCase(reportRepository);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LoginProvider(loginUseCase, checkAuthUseCase, logoutUseCase),
        ),
        ChangeNotifierProvider(
          create: (_) => WorkOrderProvider(getWorkOrdersUseCase),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductionReportProvider(submitReportUseCase),
        ),
        ChangeNotifierProvider(
          create: (_) => ReportHistoryProvider(getReportHistoryUseCase),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
    GoRoute(
      path: '/production-report',
      builder: (context, state) => const ProductionReportScreen(),
    ),
    GoRoute(
      path: '/report-history',
      builder: (context, state) => const ReportHistoryScreen(),
    ),
    GoRoute(
      path: '/completed-production',
      builder: (context, state) => const CompletedProductionScreen(),
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Production Report',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
