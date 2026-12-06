import 'package:flutter/foundation.dart';

import '../../../../core/network/api_error_handler.dart';
import '../../../../core/utils/ui_state.dart';
import '../../domain/entities/alojamiento.dart';
import '../../domain/repositories/alojamiento_repository.dart';

class AlojamientoViewModel extends ChangeNotifier {
  final AlojamientoRepository _repository;

  AlojamientoViewModel(this._repository);

  UiState<List<Alojamiento>> _state = const Initial<List<Alojamiento>>();

  UiState<List<Alojamiento>> get state => _state;

  UiState<Alojamiento> _detailState = const Initial<Alojamiento>();

  UiState<Alojamiento> get detailState => _detailState;

  String _query = '';

  String get query => _query;

  int? _selectedSectorId;

  int? get selectedSectorId => _selectedSectorId;

  List<Alojamiento> get filteredAlojamientos {
    final currentState = _state;
    if (currentState is! Data<List<Alojamiento>>) {
      return const [];
    }

    final normalizedQuery = _query.trim().toLowerCase();
    return currentState.data.where((alojamiento) {
      final matchesQuery =
          normalizedQuery.isEmpty ||
          alojamiento.titulo.toLowerCase().contains(normalizedQuery) ||
          alojamiento.tipo.toLowerCase().contains(normalizedQuery) ||
          alojamiento.direccion.toLowerCase().contains(normalizedQuery) ||
          alojamiento.descripcion.toLowerCase().contains(normalizedQuery);
      final matchesSector =
          _selectedSectorId == null ||
          alojamiento.sectorId == _selectedSectorId;

      return matchesQuery && matchesSector;
    }).toList();
  }

  Future<void> loadAlojamientos() async {
    _state = const Loading<List<Alojamiento>>();
    notifyListeners();

    try {
      final alojamientos = await _repository.getAlojamientos();
      _state = alojamientos.isEmpty
          ? const Empty<List<Alojamiento>>()
          : Data<List<Alojamiento>>(alojamientos);
    } catch (error) {
      _state = Failure<List<Alojamiento>>(ApiErrorHandler.getMessage(error));
    }

    notifyListeners();
  }

  Future<void> loadAlojamientoById(int id) async {
    _detailState = const Loading<Alojamiento>();
    notifyListeners();

    try {
      final alojamiento = await _repository.getAlojamientoById(id);
      _detailState = alojamiento == null
          ? const Empty<Alojamiento>()
          : Data<Alojamiento>(alojamiento);
    } catch (error) {
      _detailState = Failure<Alojamiento>(ApiErrorHandler.getMessage(error));
    }

    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setSelectedSector(int? sectorId) {
    _selectedSectorId = sectorId;
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _selectedSectorId = null;
    notifyListeners();
  }
}
