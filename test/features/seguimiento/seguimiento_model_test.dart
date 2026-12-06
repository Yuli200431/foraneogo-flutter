import 'package:flutter_test/flutter_test.dart';
import 'package:foraneogo_flutter/features/seguimiento/data/models/seguimiento_model.dart';

void main() {
  final json = <String, dynamic>{
    'id': 1,
    'usuario_id': 'usuario-prueba',
    'alojamiento_id': 2,
    'sector_id': 3,
    'estado': 'PENDIENTE',
    'notas': 'Visita pendiente',
    'es_favorito': true,
    'fecha_cita': '2026-12-06T16:00:00Z',
    'created_at': '2026-12-04T12:00:00Z',
    'updated_at': '2026-12-04T13:00:00Z',
  };

  test('Convierte JSON al modelo correctamente', () {
    final model = SeguimientoModel.fromJson(json);
    expect(model.id, 1);
    expect(model.usuarioId, 'usuario-prueba');
    expect(model.alojamientoId, 2);
    expect(model.sectorId, 3);
    expect(model.estado, 'PENDIENTE');
    expect(model.notas, 'Visita pendiente');
    expect(model.esFavorito, isTrue);
    expect(model.fechaCita, DateTime.utc(2026, 12, 6, 16));
    expect(model.createdAt, DateTime.utc(2026, 12, 4, 12));
    expect(model.updatedAt, DateTime.utc(2026, 12, 4, 13));
  });

  test('Acepta una fecha de cita nula', () {
    final model = SeguimientoModel.fromJson({...json, 'fecha_cita': null});
    expect(model.fechaCita, isNull);
  });

  test('Convierte el modelo a entidad conservando sus campos', () {
    final model = SeguimientoModel.fromJson(json);
    final entity = model.toEntity();
    expect(entity.id, model.id);
    expect(entity.usuarioId, model.usuarioId);
    expect(entity.alojamientoId, model.alojamientoId);
    expect(entity.sectorId, model.sectorId);
    expect(entity.estado, model.estado);
    expect(entity.notas, model.notas);
    expect(entity.esFavorito, model.esFavorito);
    expect(entity.fechaCita, model.fechaCita);
    expect(entity.createdAt, model.createdAt);
    expect(entity.updatedAt, model.updatedAt);
  });
}
