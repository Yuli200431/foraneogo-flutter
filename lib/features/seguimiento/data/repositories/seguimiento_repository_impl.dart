import '../../domain/entities/seguimiento.dart';
import '../../domain/repositories/seguimiento_repository.dart';
import '../services/seguimiento_remote_service.dart';

class SeguimientoRepositoryImpl implements SeguimientoRepository {
  final SeguimientoRemoteService _remoteService;

  SeguimientoRepositoryImpl(this._remoteService);

  @override
  Future<List<Seguimiento>> getSeguimientos() async {
    final models = await _remoteService.getSeguimientos();

    return models.map((model) => model.toEntity()).toList();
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
    final model = await _remoteService.crearSeguimiento(
      alojamientoId: alojamientoId,
      sectorId: sectorId,
      estado: estado,
      notas: notas,
      esFavorito: esFavorito,
      fechaCita: fechaCita,
    );

    return model.toEntity();
  }

  @override
  Future<Seguimiento> actualizarSeguimiento({
    required int id,
    required String estado,
    required String notas,
    required bool esFavorito,
    DateTime? fechaCita,
  }) async {
    final model = await _remoteService.actualizarSeguimiento(
      id: id,
      estado: estado,
      notas: notas,
      esFavorito: esFavorito,
      fechaCita: fechaCita,
    );

    return model.toEntity();
  }

  @override
  Future<void> eliminarSeguimiento(int id) async {
    await _remoteService.eliminarSeguimiento(id);
  }
}
