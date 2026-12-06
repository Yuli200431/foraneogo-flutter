import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

import 'package:foraneogo_flutter/main.dart';
import 'package:foraneogo_flutter/core/di/app_providers.dart';
import 'package:foraneogo_flutter/core/storage/secure_storage.dart';
import 'package:foraneogo_flutter/core/network/api_service.dart';

import 'package:foraneogo_flutter/features/catalogo/data/services/sector_remote_service.dart';
import 'package:foraneogo_flutter/features/catalogo/data/services/alojamiento_remote_service.dart';

import 'package:foraneogo_flutter/features/catalogo/domain/repositories/sector_repository.dart';
import 'package:foraneogo_flutter/features/catalogo/domain/repositories/alojamiento_repository.dart';

import 'package:foraneogo_flutter/features/catalogo/data/repositories/sector_repository_impl.dart';
import 'package:foraneogo_flutter/features/catalogo/data/repositories/alojamiento_repository_impl.dart';

void main() {
  testWidgets('ForaneoGO inicia correctamente', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: AppProviders.providers,
        child: const MyApp(),
      ),
    );

  expect(find.byType(MaterialApp), findsOneWidget);
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('Provider resuelve las ocho dependencias', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: AppProviders.providers,
        child: Builder(
          builder: (context) {
            expect(
              context.read<FlutterSecureStorage>(),
              isA<FlutterSecureStorage>(),
            );

            expect(
              context.read<SecureStorage>(),
              isA<SecureStorage>(),
            );

            expect(
              context.read<Dio>(),
              isA<Dio>(),
            );

            expect(
              context.read<ApiService>(),
              isA<ApiService>(),
            );

            expect(
              context.read<SectorRemoteService>(),
              isA<SectorRemoteService>(),
            );

            expect(
              context.read<AlojamientoRemoteService>(),
              isA<AlojamientoRemoteService>(),
            );

            expect(
              context.read<SectorRepository>(),
              isA<SectorRepositoryImpl>(),
            );

            expect(
              context.read<AlojamientoRepository>(),
              isA<AlojamientoRepositoryImpl>(),
            );

            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}