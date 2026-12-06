import '../../domain/entities/alojamiento.dart';
import '../../domain/repositories/alojamiento_repository.dart';
import '../services/alojamiento_remote_service.dart';

class AlojamientoRepositoryImpl implements AlojamientoRepository {
  final AlojamientoRemoteService _remoteService;

  AlojamientoRepositoryImpl(this._remoteService);

  @override
  Future<List<Alojamiento>> getAlojamientos() async {
    final models = await _remoteService.getAlojamientos();

    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Alojamiento?> getAlojamientoById(int id) async {
    final model = await _remoteService.getAlojamientoById(id);

    return model?.toEntity();
  }

  @override
  Future<List<Alojamiento>> getAlojamientosBySector(
    int sectorId,
  ) async {
    final models = await _remoteService.getAlojamientosBySector(
      sectorId,
    );

    return models.map((model) => model.toEntity()).toList();
  }
}