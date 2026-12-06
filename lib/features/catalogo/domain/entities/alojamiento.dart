class Alojamiento {
  final int id;
  final String titulo;
  final String tipo;
  final double precioMensual;
  final int habitaciones;
  final int sectorId;
  final String direccion;
  final String? imagenUrl;
  final bool tieneWifi;
  final bool tieneAgua;
  final bool tieneLuz;
  final bool lavanderia;
  final bool amoblado;
  final String descripcion;
  final String telefonoPropietario;
  final String whatsappPropietario;
  final double calificacion;
  final DateTime createdAt;

  const Alojamiento({
    required this.id,
    required this.titulo,
    required this.tipo,
    required this.precioMensual,
    required this.habitaciones,
    required this.sectorId,
    required this.direccion,
    this.imagenUrl,
    required this.tieneWifi,
    required this.tieneAgua,
    required this.tieneLuz,
    required this.lavanderia,
    required this.amoblado,
    required this.descripcion,
    required this.telefonoPropietario,
    required this.whatsappPropietario,
    required this.calificacion,
    required this.createdAt,
  });
}