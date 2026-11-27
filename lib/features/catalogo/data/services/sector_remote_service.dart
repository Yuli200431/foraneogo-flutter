import '../../../../core/network/api_service.dart';
import '../models/sector_model.dart';

class SectorRemoteService {
  final ApiService _apiService;

  SectorRemoteService(this._apiService);

  Future<List<SectorModel>> getSectores() async {
    final response = await _apiService.get(
      '/rest/v1/sectores',
      queryParameters: {
        'select': '*',
        'order': 'nombre.asc',
      },
    );

    final data = response.data as List<dynamic>;

    return data
        .map((json) => SectorModel.fromJson(
              json as Map<String, dynamic>,
            ))
        .toList();
  }

  Future<SectorModel?> getSectorById(int id) async {
    final response = await _apiService.get(
      '/rest/v1/sectores',
      queryParameters: {
        'select': '*',
        'id': 'eq.$id',
        'limit': 1,
      },
    );

    final data = response.data as List<dynamic>;

    if (data.isEmpty) {
      return null;
    }

    return SectorModel.fromJson(
      data.first as Map<String, dynamic>,
    );
  }
}