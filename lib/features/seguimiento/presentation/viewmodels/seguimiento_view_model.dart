import 'package:flutter/foundation.dart';

import '../../../../core/network/api_error_handler.dart';
import '../../../../core/utils/ui_state.dart';
import '../../domain/entities/seguimiento.dart';
import '../../domain/repositories/seguimiento_repository.dart';

class SeguimientoViewModel extends ChangeNotifier {
  final SeguimientoRepository _repository;

  SeguimientoViewModel(this._repository);

  UiState<List<Seguimiento>> _state = const Initial<List<Seguimiento>>();

  UiState<List<Seguimiento>> get state => _state;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<Seguimiento> _seguimientos = [];

  List<Seguimiento> get seguimientos => List.unmodifiable(_seguimientos);

  List<Seguimiento> get favoritos =>
      _seguimientos.where((s) => s.esFavorito).toList();

  Future<void> loadSeguimientos() async {
    _state = const Loading<List<Seguimiento>>();
    _seguimientos = [];
    notifyListeners();

    try {
      _seguimientos = await _repository.getSeguimientos();

      _state = _seguimientos.isEmpty
          ? const Empty<List<Seguimiento>>()
          : Data<List<Seguimiento>>(List.unmodifiable(_seguimientos));
    } catch (error) {
      _state = Failure<List<Seguimiento>>(ApiErrorHandler.getMessage(error));
    }

    notifyListeners();
  }

  Future<bool> _ejecutarOperacion(Future<void> Function() operacion) async {
    if (_isSaving) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await operacion();
      await loadSeguimientos();
      return true;
    } catch (error) {
      _errorMessage = ApiErrorHandler.getMessage(error);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> crearSeguimiento({
    required int alojamientoId,
    required int sectorId,
    required String estado,
    required String notas,
    required bool esFavorito,
    DateTime? fechaCita,
  }) {
    return _ejecutarOperacion(() async {
      await _repository.crearSeguimiento(
        alojamientoId: alojamientoId,
        sectorId: sectorId,
        estado: estado,
        notas: notas.trim(),
        esFavorito: esFavorito,
        fechaCita: fechaCita,
      );
    });
  }

  Future<bool> actualizarSeguimiento({
    required int id,
    required String estado,
    required String notas,
    required bool esFavorito,
    DateTime? fechaCita,
  }) {
    return _ejecutarOperacion(() async {
      await _repository.actualizarSeguimiento(
        id: id,
        estado: estado,
        notas: notas.trim(),
        esFavorito: esFavorito,
        fechaCita: fechaCita,
      );
    });
  }

  Future<bool> eliminarSeguimiento(int id) {
    return _ejecutarOperacion(() async {
      await _repository.eliminarSeguimiento(id);
    });
  }

  Future<bool> toggleFavorito(Seguimiento seguimiento) {
    return actualizarSeguimiento(
      id: seguimiento.id,
      estado: seguimiento.estado,
      notas: seguimiento.notas,
      esFavorito: !seguimiento.esFavorito,
      fechaCita: seguimiento.fechaCita,
    );
  }
}
