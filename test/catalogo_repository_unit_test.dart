import 'package:flutter_test/flutter_test.dart';

import 'package:foraneogo_flutter/features/catalogo/data/models/sector_model.dart';
import 'package:foraneogo_flutter/features/catalogo/data/services/sector_remote_service.dart';
import 'package:foraneogo_flutter/features/catalogo/data/repositories/sector_repository_impl.dart';

class FakeSectorRemoteService implements SectorRemoteService {
  bool shouldFail = false;

  final List<SectorModel> sectores = [
    SectorModel(
      id: 1,
      nombre: 'Barbasquillo',
      createdAt: DateTime(2026, 11, 26),
    ),
    SectorModel(
      id: 2,
      nombre: 'Sector UNAM',
      createdAt: DateTime(2026, 11, 26),
    ),
  ];

  @override
  Future<List<SectorModel>> getSectores() async {
    if (shouldFail) {
      throw Exception('Error de conexión simulado');
    }

    return sectores;
  }

  @override
  Future<SectorModel?> getSectorById(int id) async {
    for (final sector in sectores) {
      if (sector.id == id) {
        return sector;
      }
    }

    return null;
  }
}

void main() {
  late FakeSectorRemoteService fakeService;
  late SectorRepositoryImpl repository;

  setUp(() {
    fakeService = FakeSectorRemoteService();
    repository = SectorRepositoryImpl(fakeService);
  });

  group('SectorRepositoryImpl', () {
    test('Obtiene y convierte los sectores correctamente', () async {
      final result = await repository.getSectores();

      expect(result.length, 2);
      expect(result.first.id, 1);
      expect(result.first.nombre, 'Barbasquillo');
    });

    test('Obtiene un sector por su identificador', () async {
      final result = await repository.getSectorById(2);

      expect(result, isNotNull);
      expect(result?.nombre, 'Sector UNAM');
    });

    test('Devuelve null cuando el sector no existe', () async {
      final result = await repository.getSectorById(99);

      expect(result, isNull);
    });

    test('Propaga los errores del servicio remoto', () async {
      fakeService.shouldFail = true;

      await expectLater(repository.getSectores(), throwsA(isA<Exception>()));
    });
  });
}
