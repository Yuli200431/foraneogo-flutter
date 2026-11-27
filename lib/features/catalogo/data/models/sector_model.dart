import '../../domain/entities/sector.dart';

class SectorModel {
  final int id;
  final String nombre;
  final DateTime createdAt;

  const SectorModel({
    required this.id,
    required this.nombre,
    required this.createdAt,
  });

  factory SectorModel.fromJson(Map<String, dynamic> json) {
    return SectorModel(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Sector toEntity() {
    return Sector(
      id: id,
      nombre: nombre,
      createdAt: createdAt,
    );
  }
}