import '../../../../core/network/api_service.dart';
import '../models/alojamiento_model.dart';

class AlojamientoRemoteService {
  final ApiService _apiService;

  AlojamientoRemoteService(this._apiService);

  Future<List<AlojamientoModel>> getAlojamientos() async {
    final response = await _apiService.get(
      '/rest/v1/alojamientos',
      queryParameters: {
        'select': '*',
        'order': 'titulo.asc',
      },
    );

    final data = response.data as List<dynamic>;

    return data
        .map((json) => AlojamientoModel.fromJson(
              json as Map<String, dynamic>,
            ))
        .toList();
  }

  Future<AlojamientoModel?> getAlojamientoById(int id) async {
    final response = await _apiService.get(
      '/rest/v1/alojamientos',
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

    return AlojamientoModel.fromJson(
      data.first as Map<String, dynamic>,
    );
  }

  Future<List<AlojamientoModel>> getAlojamientosBySector(
    int sectorId,
  ) async {
    final response = await _apiService.get(
      '/rest/v1/alojamientos',
      queryParameters: {
        'select': '*',
        'sector_id': 'eq.$sectorId',
        'order': 'titulo.asc',
      },
    );

    final data = response.data as List<dynamic>;

    return data
        .map((json) => AlojamientoModel.fromJson(
              json as Map<String, dynamic>,
            ))
        .toList();
  }
}