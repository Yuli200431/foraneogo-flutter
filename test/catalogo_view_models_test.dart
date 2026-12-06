import 'package:flutter_test/flutter_test.dart';

import 'package:foraneogo_flutter/core/utils/ui_state.dart';
import 'package:foraneogo_flutter/features/catalogo/domain/entities/alojamiento.dart';
import 'package:foraneogo_flutter/features/catalogo/domain/entities/sector.dart';
import 'package:foraneogo_flutter/features/catalogo/domain/repositories/alojamiento_repository.dart';
import 'package:foraneogo_flutter/features/catalogo/domain/repositories/sector_repository.dart';
import 'package:foraneogo_flutter/features/catalogo/presentation/viewmodels/alojamiento_view_model.dart';
import 'package:foraneogo_flutter/features/catalogo/presentation/viewmodels/sector_view_model.dart';

class FakeSectorRepository implements SectorRepository {
  bool shouldFail = false;
  List<Sector> sectores = [
    Sector(id: 1, nombre: 'Centro', createdAt: DateTime(2026)),
  ];

  @override
  Future<List<Sector>> getSectores() async {
    if (shouldFail) throw Exception('Fallo simulado');
    return sectores;
  }

  @override
  Future<Sector?> getSectorById(int id) async {
    final matches = sectores.where((sector) => sector.id == id);
    return matches.isEmpty ? null : matches.first;
  }
}

class FakeAlojamientoRepository implements AlojamientoRepository {
  bool shouldFail = false;
  final List<Alojamiento> alojamientos = [
    _alojamiento(
      id: 1,
      titulo: 'Habitación Centro',
      sectorId: 1,
      direccion: 'Av. Central',
    ),
    _alojamiento(
      id: 2,
      titulo: 'Suite Norte',
      sectorId: 2,
      direccion: 'Calle Norte',
    ),
  ];

  @override
  Future<List<Alojamiento>> getAlojamientos() async {
    if (shouldFail) throw Exception('Fallo simulado');
    return alojamientos;
  }

  @override
  Future<Alojamiento?> getAlojamientoById(int id) async {
    if (shouldFail) throw Exception('Fallo simulado');
    final matches = alojamientos.where((item) => item.id == id);
    return matches.isEmpty ? null : matches.first;
  }

  @override
  Future<List<Alojamiento>> getAlojamientosBySector(int sectorId) async =>
      alojamientos.where((item) => item.sectorId == sectorId).toList();
}

Alojamiento _alojamiento({
  required int id,
  required String titulo,
  required int sectorId,
  required String direccion,
}) {
  return Alojamiento(
    id: id,
    titulo: titulo,
    tipo: 'Habitación',
    precioMensual: 250,
    habitaciones: 1,
    sectorId: sectorId,
    direccion: direccion,
    tieneWifi: true,
    tieneAgua: true,
    tieneLuz: true,
    lavanderia: false,
    amoblado: true,
    descripcion: 'Alojamiento de prueba',
    telefonoPropietario: '0991234567',
    whatsappPropietario: '593991234567',
    calificacion: 4.5,
    createdAt: DateTime(2026),
  );
}

void main() {
  group('SectorViewModel', () {
    late FakeSectorRepository repository;
    late SectorViewModel viewModel;

    setUp(() {
      repository = FakeSectorRepository();
      viewModel = SectorViewModel(repository);
    });

    tearDown(() => viewModel.dispose());

    test('expone sectores cargados y estado vacío', () async {
      await viewModel.loadSectores();
      expect(viewModel.state, isA<Data<List<Sector>>>());

      repository.sectores = [];
      await viewModel.loadSectores();
      expect(viewModel.state, isA<Empty<List<Sector>>>());
    });

    test('expone el error y permite reintentar', () async {
      repository.shouldFail = true;
      await viewModel.loadSectores();
      expect(viewModel.state, isA<Failure<List<Sector>>>());

      repository.shouldFail = false;
      await viewModel.loadSectores();
      expect(viewModel.state, isA<Data<List<Sector>>>());
    });
  });

  group('AlojamientoViewModel', () {
    late FakeAlojamientoRepository repository;
    late AlojamientoViewModel viewModel;

    setUp(() {
      repository = FakeAlojamientoRepository();
      viewModel = AlojamientoViewModel(repository);
    });

    tearDown(() => viewModel.dispose());

    test('combina búsqueda por texto y filtro de sector', () async {
      await viewModel.loadAlojamientos();
      viewModel.setQuery('centro');
      viewModel.setSelectedSector(1);

      expect(viewModel.filteredAlojamientos.map((item) => item.id), [1]);

      viewModel.setSelectedSector(2);
      expect(viewModel.filteredAlojamientos, isEmpty);

      viewModel.clearFilters();
      expect(viewModel.filteredAlojamientos, hasLength(2));
    });

    test('muestra errores, permite reintento y carga el detalle', () async {
      repository.shouldFail = true;
      await viewModel.loadAlojamientos();
      expect(viewModel.state, isA<Failure<List<Alojamiento>>>());

      repository.shouldFail = false;
      await viewModel.loadAlojamientos();
      expect(viewModel.state, isA<Data<List<Alojamiento>>>());

      await viewModel.loadAlojamientoById(99);
      expect(viewModel.detailState, isA<Empty<Alojamiento>>());

      await viewModel.loadAlojamientoById(1);
      expect(viewModel.detailState, isA<Data<Alojamiento>>());
    });
  });
}
