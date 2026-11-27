import '../entities/sector.dart';

abstract class SectorRepository {
  Future<List<Sector>> getSectores();

  Future<Sector?> getSectorById(int id);
}