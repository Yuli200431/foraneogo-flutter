import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:foraneogo_flutter/core/storage/secure_storage.dart';
import 'package:foraneogo_flutter/core/network/dio_client.dart';
import 'package:foraneogo_flutter/core/network/api_service.dart';

import 'package:foraneogo_flutter/features/catalogo/data/services/sector_remote_service.dart';
import 'package:foraneogo_flutter/features/catalogo/data/services/alojamiento_remote_service.dart';
import 'package:foraneogo_flutter/features/catalogo/data/repositories/sector_repository_impl.dart';
import 'package:foraneogo_flutter/features/catalogo/data/repositories/alojamiento_repository_impl.dart';

class TestSecureStorage extends SecureStorage {
  final String token;

  TestSecureStorage(this.token)
      : super(const FlutterSecureStorage());

  @override
  Future<String?> getAccessToken() async {
    return token;
  }
}

void main() {
  final token =
      Platform.environment['FORANEOGO_TEST_ACCESS_TOKEN'];

  late SectorRepositoryImpl sectorRepository;
  late AlojamientoRepositoryImpl alojamientoRepository;

  setUpAll(() {
    expect(token, isNotNull);
    expect(token, isNotEmpty);

    final secureStorage = TestSecureStorage(token!);
    final dio = DioClient.create(secureStorage);
    final apiService = ApiService(dio);

    addTearDown(() => dio.close());

    sectorRepository = SectorRepositoryImpl(
      SectorRemoteService(apiService),
    );

    alojamientoRepository = AlojamientoRepositoryImpl(
      AlojamientoRemoteService(apiService),
    );
  });

  group('Pruebas del repositorio de sectores', () {
    test('Obtener todos los sectores', () async {
      final sectores = await sectorRepository.getSectores();

      expect(sectores.length, 3);
    });

    test('Obtener un sector por ID', () async {
      final sector = await sectorRepository.getSectorById(1);

      expect(sector, isNotNull);
      expect(sector?.nombre, 'Barbasquillo');
    });

    test('Consultar un sector inexistente', () async {
      final sector = await sectorRepository.getSectorById(-1);

      expect(sector, isNull);
    });
  });

  group('Pruebas del repositorio de alojamientos', () {
    test('Obtener todos los alojamientos', () async {
      final alojamientos =
          await alojamientoRepository.getAlojamientos();

      expect(alojamientos.length, 6);
    });

    test('Obtener un alojamiento por ID', () async {
      final alojamiento =
          await alojamientoRepository.getAlojamientoById(1);

      expect(alojamiento, isNotNull);
      expect(alojamiento?.titulo, 'Habitación Amueblada');
      expect(alojamiento?.precioMensual, 250.0);
    });

    test('Filtrar alojamientos por sector', () async {
      final alojamientos =
          await alojamientoRepository.getAlojamientosBySector(1);

      expect(alojamientos.length, 2);
      expect(
        alojamientos.every((item) => item.sectorId == 1),
        isTrue,
      );
    });

    test('Consultar un alojamiento inexistente', () async {
      final alojamiento =
          await alojamientoRepository.getAlojamientoById(-1);

      expect(alojamiento, isNull);
    });

    test('Filtrar por un sector inexistente', () async {
      final alojamientos =
          await alojamientoRepository.getAlojamientosBySector(-1);

      expect(alojamientos, isEmpty);
    });
  });
}