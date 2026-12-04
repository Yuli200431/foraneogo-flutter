class Seguimiento {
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

  const Seguimiento({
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

  static const estados = [
    'PENDIENTE',
    'CONTACTADO',
    'PENDIENTE_VISITA',
    'DESCARTADO',
  ];
}
