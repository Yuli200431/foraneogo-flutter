import '../entities/alojamiento.dart';

abstract class AlojamientoRepository {
  Future<List<Alojamiento>> getAlojamientos();

  Future<Alojamiento?> getAlojamientoById(int id);

  Future<List<Alojamiento>> getAlojamientosBySector(
    int sectorId,
  );
}