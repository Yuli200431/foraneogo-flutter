import '../../domain/entities/sector.dart';
import '../../domain/repositories/sector_repository.dart';
import '../services/sector_remote_service.dart';

class SectorRepositoryImpl implements SectorRepository {
  final SectorRemoteService _remoteService;

  SectorRepositoryImpl(this._remoteService);

  @override
  Future<List<Sector>> getSectores() async {
    final models = await _remoteService.getSectores();

    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Sector?> getSectorById(int id) async {
    final model = await _remoteService.getSectorById(id);

    return model?.toEntity();
  }
}