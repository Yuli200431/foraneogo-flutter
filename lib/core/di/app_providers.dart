import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

// Infraestructura compartida
import '../storage/secure_storage.dart';
import '../network/dio_client.dart';
import '../network/api_service.dart';

// Servicios remotos
import '../../features/catalogo/data/services/sector_remote_service.dart';
import '../../features/catalogo/data/services/alojamiento_remote_service.dart';

// Contratos de repositorios
import '../../features/catalogo/domain/repositories/sector_repository.dart';
import '../../features/catalogo/domain/repositories/alojamiento_repository.dart';

// Implementaciones de repositorios
import '../../features/catalogo/data/repositories/sector_repository_impl.dart';
import '../../features/catalogo/data/repositories/alojamiento_repository_impl.dart';

import '../../features/auth/data/services/auth_remote_service.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';

import '../../features/auth/presentation/viewmodels/auth_view_model.dart';
import '../../features/catalogo/presentation/viewmodels/alojamiento_view_model.dart';
import '../../features/catalogo/presentation/viewmodels/sector_view_model.dart';

import '../../features/seguimiento/data/services/seguimiento_remote_service.dart';
import '../../features/seguimiento/domain/repositories/seguimiento_repository.dart';
import '../../features/seguimiento/data/repositories/seguimiento_repository_impl.dart';
import '../../features/seguimiento/presentation/viewmodels/seguimiento_view_model.dart';

class AppProviders {
  AppProviders._();

  static List<SingleChildWidget> get providers => [
    // 1. Almacenamiento seguro
    Provider<FlutterSecureStorage>(create: (_) => const FlutterSecureStorage()),

    Provider<SecureStorage>(
      create: (context) => SecureStorage(context.read<FlutterSecureStorage>()),
    ),

    // 2. Comunicación HTTP
    Provider<Dio>(
      create: (context) => DioClient.create(context.read<SecureStorage>()),
      dispose: (_, dio) => dio.close(),
    ),

    Provider<ApiService>(create: (context) => ApiService(context.read<Dio>())),

    // 3. Servicios remotos del catálogo
    Provider<SectorRemoteService>(
      create: (context) => SectorRemoteService(context.read<ApiService>()),
    ),

    Provider<AlojamientoRemoteService>(
      create: (context) => AlojamientoRemoteService(context.read<ApiService>()),
    ),

    // 4. Repositorios del catálogo
    Provider<SectorRepository>(
      create: (context) =>
          SectorRepositoryImpl(context.read<SectorRemoteService>()),
    ),

    Provider<AlojamientoRepository>(
      create: (context) =>
          AlojamientoRepositoryImpl(context.read<AlojamientoRemoteService>()),
    ),

    // 5. Dependencias de autenticación
    Provider<AuthRemoteService>(
      create: (context) => AuthRemoteService(context.read<ApiService>()),
    ),

    Provider<AuthRepository>(
      create: (context) => AuthRepositoryImpl(
        context.read<AuthRemoteService>(),
        context.read<SecureStorage>(),
      ),
    ),

    // ViewModel de autenticación
    ChangeNotifierProvider<AuthViewModel>(
      lazy: false,
      create: (context) =>
          AuthViewModel(context.read<AuthRepository>())..restoreSession(),
    ),

    // 6. ViewModels del catálogo
    ChangeNotifierProvider<SectorViewModel>(
      create: (context) => SectorViewModel(context.read<SectorRepository>()),
    ),

    ChangeNotifierProvider<AlojamientoViewModel>(
      create: (context) =>
          AlojamientoViewModel(context.read<AlojamientoRepository>()),
    ),

    // 7. Dependencias de seguimiento
    Provider<SeguimientoRemoteService>(
      create: (context) => SeguimientoRemoteService(context.read<ApiService>()),
    ),

    Provider<SeguimientoRepository>(
      create: (context) =>
          SeguimientoRepositoryImpl(context.read<SeguimientoRemoteService>()),
    ),

    ChangeNotifierProvider<SeguimientoViewModel>(
      create: (context) =>
          SeguimientoViewModel(context.read<SeguimientoRepository>()),
    ),
  ];
}
