import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/di/app_providers.dart';
import 'core/theme/app_theme.dart';

import 'core/routing/app_router.dart';
import 'features/auth/presentation/viewmodels/auth_view_model.dart';

import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';

import 'core/network/token_refresh_interceptor.dart';
import 'core/storage/secure_storage.dart';
import 'features/auth/domain/repositories/auth_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (!AppConfig.isConfigured) {
    runApp(const ConfigurationErrorApp());
    return;
  }

  runApp(
    MultiProvider(providers: AppProviders.providers, child: const MyApp()),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthViewModel _authViewModel;
  late final GoRouter _router;
  late final TokenRefreshInterceptor _tokenRefreshInterceptor;
  late final Dio _dio;

  @override
  void initState() {
    super.initState();

    _authViewModel = context.read<AuthViewModel>();
    _router = AppRouter.create(_authViewModel);

    _dio = context.read<Dio>();
    final authRepository = context.read<AuthRepository>();
    final secureStorage = context.read<SecureStorage>();

    _tokenRefreshInterceptor = TokenRefreshInterceptor(
      dio: _dio,
      refreshSession: () async {
        final user = await authRepository.refreshSession();
        return user != null;
      },
      getAccessToken: secureStorage.getAccessToken,
      onSessionExpired: _authViewModel.onSessionExpired,
    );

    _dio.interceptors.add(_tokenRefreshInterceptor);
  }

  @override
  void dispose() {
    _dio.interceptors.remove(_tokenRefreshInterceptor);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
    );
  }
}

class ConfigurationErrorApp extends StatelessWidget {
  const ConfigurationErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 64),
                  SizedBox(height: 16),
                  Text(
                    'Error de configuración',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12),
                  Text(
                    AppConfig.configurationError,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
