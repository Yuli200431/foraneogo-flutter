import '../entities/seguimiento.dart';

abstract class SeguimientoRepository {
  Future<List<Seguimiento>> getSeguimientos();

  Future<Seguimiento> crearSeguimiento({
    required int alojamientoId,
    required int sectorId,
    required String estado,
    required String notas,
    required bool esFavorito,
    DateTime? fechaCita,
  });

  Future<Seguimiento> actualizarSeguimiento({
    required int id,
    required String estado,
    required String notas,
    required bool esFavorito,
    DateTime? fechaCita,
  });

  Future<void> eliminarSeguimiento(int id);
}
