import 'package:dio/dio.dart';

import '../../../../core/network/api_service.dart';
import '../models/seguimiento_model.dart';

class SeguimientoRemoteService {
  final ApiService _apiService;

  SeguimientoRemoteService(this._apiService);

  static const String _path = '/rest/v1/seguimientos';

  Future<List<SeguimientoModel>> getSeguimientos() async {
    final response = await _apiService.get(
      _path,
      queryParameters: {'select': '*', 'order': 'updated_at.desc'},
    );

    final data = response.data as List<dynamic>;

    return data
        .map((json) => SeguimientoModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<SeguimientoModel> crearSeguimiento({
    required int alojamientoId,
    required int sectorId,
    required String estado,
    required String notas,
    required bool esFavorito,
    DateTime? fechaCita,
  }) async {
    final response = await _apiService.post(
      _path,
      data: {
        'alojamiento_id': alojamientoId,
        'sector_id': sectorId,
        'estado': estado,
        'notas': notas,
        'es_favorito': esFavorito,
        'fecha_cita': fechaCita?.toUtc().toIso8601String(),
      },
      options: Options(headers: {'Prefer': 'return=representation'}),
    );

    final data = response.data as List<dynamic>;

    return SeguimientoModel.fromJson(data.first as Map<String, dynamic>);
  }

  Future<SeguimientoModel> actualizarSeguimiento({
    required int id,
    required String estado,
    required String notas,
    required bool esFavorito,
    DateTime? fechaCita,
  }) async {
    final response = await _apiService.patch(
      _path,
      queryParameters: {'id': 'eq.$id'},
      data: {
        'estado': estado,
        'notas': notas,
        'es_favorito': esFavorito,
        'fecha_cita': fechaCita?.toUtc().toIso8601String(),
      },
      options: Options(headers: {'Prefer': 'return=representation'}),
    );

    final data = response.data as List<dynamic>;

    if (data.isEmpty) {
      throw StateError('No se encontró el seguimiento');
    }

    return SeguimientoModel.fromJson(data.first as Map<String, dynamic>);
  }

  Future<void> eliminarSeguimiento(int id) async {
    final response = await _apiService.delete(
      _path,
      queryParameters: {'id': 'eq.$id'},
      options: Options(headers: {'Prefer': 'return=representation'}),
    );

    final data = response.data as List<dynamic>;

    if (data.isEmpty) {
      throw StateError('No se encontró el seguimiento');
    }
  }
}
