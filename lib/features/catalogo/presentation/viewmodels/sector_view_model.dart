import 'package:flutter/foundation.dart';

import '../../../../core/network/api_error_handler.dart';
import '../../../../core/utils/ui_state.dart';
import '../../domain/entities/sector.dart';
import '../../domain/repositories/sector_repository.dart';

class SectorViewModel extends ChangeNotifier {
  final SectorRepository _repository;

  SectorViewModel(this._repository);

  UiState<List<Sector>> _state = const Initial<List<Sector>>();

  UiState<List<Sector>> get state => _state;

  Future<void> loadSectores() async {
    _state = const Loading<List<Sector>>();
    notifyListeners();

    try {
      final sectores = await _repository.getSectores();
      _state = sectores.isEmpty
          ? const Empty<List<Sector>>()
          : Data<List<Sector>>(sectores);
    } catch (error) {
      _state = Failure<List<Sector>>(ApiErrorHandler.getMessage(error));
    }

    notifyListeners();
  }
}
