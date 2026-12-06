import 'package:flutter_test/flutter_test.dart';
import 'package:foraneogo_flutter/core/utils/ui_state.dart';
import 'package:foraneogo_flutter/features/seguimiento/domain/entities/seguimiento.dart';
import 'package:foraneogo_flutter/features/seguimiento/domain/repositories/seguimiento_repository.dart';
import 'package:foraneogo_flutter/features/seguimiento/presentation/viewmodels/seguimiento_view_model.dart';

class FakeSeguimientoRepository implements SeguimientoRepository {
  final List<Seguimiento> registros = [];
  bool fallar = false;
  int _nextId = 1;

  void _verificar() {
    if (fallar) throw Exception('Error simulado');
  }

  @override
  Future<List<Seguimiento>> getSeguimientos() async {
    _verificar();
    return List.of(registros);
  }

  @override
  Future<Seguimiento> crearSeguimiento({
    required int alojamientoId,
    required int sectorId,
    required String estado,
    required String notas,
    required bool esFavorito,
    DateTime? fechaCita,
  }) async {
    _verificar();
    final registro = Seguimiento(
      id: _nextId++,
      usuarioId: 'usuario-prueba',
      alojamientoId: alojamientoId,
      sectorId: sectorId,
      estado: estado,
      notas: notas,
      esFavorito: esFavorito,
      fechaCita: fechaCita,
      createdAt: DateTime.utc(2026, 12, 4),
      updatedAt: DateTime.utc(2026, 12, 4),
    );
    registros.add(registro);
    return registro;
  }

  @override
  Future<Seguimiento> actualizarSeguimiento({
    required int id,
    required String estado,
    required String notas,
    required bool esFavorito,
    DateTime? fechaCita,
  }) async {
    _verificar();
    final index = registros.indexWhere((s) => s.id == id);
    final anterior = registros[index];
    final registro = Seguimiento(
      id: id,
      usuarioId: anterior.usuarioId,
      alojamientoId: anterior.alojamientoId,
      sectorId: anterior.sectorId,
      estado: estado,
      notas: notas,
      esFavorito: esFavorito,
      fechaCita: fechaCita,
      createdAt: anterior.createdAt,
      updatedAt: DateTime.utc(2026, 12, 5),
    );
    registros[index] = registro;
    return registro;
  }

  @override
  Future<void> eliminarSeguimiento(int id) async {
    _verificar();
    registros.removeWhere((s) => s.id == id);
  }
}

void main() {
  late FakeSeguimientoRepository repo;
  late SeguimientoViewModel vm;

  setUp(() {
    repo = FakeSeguimientoRepository();
    vm = SeguimientoViewModel(repo);
  });
  tearDown(() => vm.dispose());

  Future<bool> crear({bool favorito = false, int alojamientoId = 2}) {
    return vm.crearSeguimiento(
      alojamientoId: alojamientoId,
      sectorId: 3,
      estado: 'PENDIENTE',
      notas: '  Visita pendiente  ',
      esFavorito: favorito,
    );
  }

  test('Comienza en estado Initial', () {
    expect(vm.state, isA<Initial<List<Seguimiento>>>());
  });

  test('Emite Loading y luego Empty cuando no hay registros', () async {
    final carga = vm.loadSeguimientos();
    expect(vm.state, isA<Loading<List<Seguimiento>>>());
    await carga;
    expect(vm.state, isA<Empty<List<Seguimiento>>>());
  });

  test('Carga registros y emite Data', () async {
    await repo.crearSeguimiento(
      alojamientoId: 2,
      sectorId: 3,
      estado: 'PENDIENTE',
      notas: 'Prueba',
      esFavorito: false,
    );
    await vm.loadSeguimientos();
    expect(vm.state, isA<Data<List<Seguimiento>>>());
    expect(vm.seguimientos, hasLength(1));
  });

  test('Emite Failure ante un error y permite reintentar', () async {
    repo.fallar = true;
    await vm.loadSeguimientos();
    expect(vm.state, isA<Failure<List<Seguimiento>>>());
    repo.fallar = false;
    await vm.loadSeguimientos();
    expect(vm.state, isA<Empty<List<Seguimiento>>>());
  });

  test('Crea un seguimiento y limpia espacios de las notas', () async {
    expect(await crear(), isTrue);
    expect(vm.seguimientos.single.notas, 'Visita pendiente');
    expect(vm.isSaving, isFalse);
  });

  test('Actualiza estado, notas y fecha de cita', () async {
    await crear();
    final fecha = DateTime.utc(2026, 12, 6, 16);
    expect(
      await vm.actualizarSeguimiento(
        id: vm.seguimientos.single.id,
        estado: 'CONTACTADO',
        notas: '  Visita coordinada  ',
        esFavorito: true,
        fechaCita: fecha,
      ),
      isTrue,
    );
    final registro = vm.seguimientos.single;
    expect(registro.estado, 'CONTACTADO');
    expect(registro.notas, 'Visita coordinada');
    expect(registro.fechaCita, fecha);
    expect(registro.esFavorito, isTrue);
  });

  test('Filtra favoritos y permite activar y desactivar el favorito', () async {
    await crear(favorito: true);
    await crear(alojamientoId: 4);
    expect(vm.favoritos, hasLength(1));
    expect(await vm.toggleFavorito(vm.seguimientos.last), isTrue);
    expect(vm.favoritos, hasLength(2));
    expect(await vm.toggleFavorito(vm.seguimientos.last), isTrue);
    expect(vm.favoritos, hasLength(1));
  });

  test('Elimina un registro y emite Empty', () async {
    await crear();
    expect(await vm.eliminarSeguimiento(vm.seguimientos.single.id), isTrue);
    expect(vm.seguimientos, isEmpty);
    expect(vm.state, isA<Empty<List<Seguimiento>>>());
  });

  test('Controla errores al guardar y restablece isSaving', () async {
    repo.fallar = true;
    expect(await crear(), isFalse);
    expect(vm.errorMessage, isNotEmpty);
    expect(vm.isSaving, isFalse);
    expect(vm.seguimientos, isEmpty);
  });
}
