import '../../domain/entities/seguimiento.dart';

class SeguimientoModel {
  final int id;
  final String usuarioId;
  final int alojamientoId;
  final int sectorId;
  final String estado;
  final String notas;
  final bool esFavorito;
  final DateTime? fechaCita;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SeguimientoModel({
    required this.id,
    required this.usuarioId,
    required this.alojamientoId,
    required this.sectorId,
    required this.estado,
    required this.notas,
    required this.esFavorito,
    this.fechaCita,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SeguimientoModel.fromJson(Map<String, dynamic> json) {
    return SeguimientoModel(
      id: json['id'] as int,
      usuarioId: json['usuario_id'] as String,
      alojamientoId: json['alojamiento_id'] as int,
      sectorId: json['sector_id'] as int,
      estado: json['estado'] as String,
      notas: json['notas'] as String,
      esFavorito: json['es_favorito'] as bool,
      fechaCita: json['fecha_cita'] == null
          ? null
          : DateTime.parse(json['fecha_cita'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Seguimiento toEntity() {
    return Seguimiento(
      id: id,
      usuarioId: usuarioId,
      alojamientoId: alojamientoId,
      sectorId: sectorId,
      estado: estado,
      notas: notas,
      esFavorito: esFavorito,
      fechaCita: fechaCita,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
