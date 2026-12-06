import '../../domain/entities/alojamiento.dart';

class AlojamientoModel {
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

  const AlojamientoModel({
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

  factory AlojamientoModel.fromJson(Map<String, dynamic> json) {
    return AlojamientoModel(
      id: json['id'] as int,
      titulo: json['titulo'] as String,
      tipo: json['tipo'] as String,
      precioMensual: (json['precio_mensual'] as num).toDouble(),
      habitaciones: json['habitaciones'] as int,
      sectorId: json['sector_id'] as int,
      direccion: json['direccion'] as String,
      imagenUrl: json['imagen_url'] as String?,
      tieneWifi: json['tiene_wifi'] as bool,
      tieneAgua: json['tiene_agua'] as bool,
      tieneLuz: json['tiene_luz'] as bool,
      lavanderia: json['lavanderia'] as bool,
      amoblado: json['amoblado'] as bool,
      descripcion: json['descripcion'] as String,
      telefonoPropietario: json['telefono_propietario'] as String,
      whatsappPropietario: json['whatsapp_propietario'] as String,
      calificacion: (json['calificacion'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Alojamiento toEntity() {
    return Alojamiento(
      id: id,
      titulo: titulo,
      tipo: tipo,
      precioMensual: precioMensual,
      habitaciones: habitaciones,
      sectorId: sectorId,
      direccion: direccion,
      imagenUrl: imagenUrl,
      tieneWifi: tieneWifi,
      tieneAgua: tieneAgua,
      tieneLuz: tieneLuz,
      lavanderia: lavanderia,
      amoblado: amoblado,
      descripcion: descripcion,
      telefonoPropietario: telefonoPropietario,
      whatsappPropietario: whatsappPropietario,
      calificacion: calificacion,
      createdAt: createdAt,
    );
  }
}