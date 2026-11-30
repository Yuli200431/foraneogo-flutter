import 'package:flutter/foundation.dart';

import '../../../../core/utils/ui_state.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/network/api_error_handler.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  AuthViewModel(this._authRepository);

  UiState<AuthUser> _state = const Initial<AuthUser>();

  UiState<AuthUser> get state => _state;

  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;

  String? _successMessage;

  String? get successMessage => _successMessage;

  bool get isAuthenticated => _currentUser != null;

  bool _isSessionChecked = false;

  bool get isSessionChecked => _isSessionChecked;

  void _setState(UiState<AuthUser> newState) {
    _state = newState;
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    _successMessage = null;
    _setState(const Loading<AuthUser>());

    try {
      final user = await _authRepository.signIn(
        email: email.trim(),
        password: password,
      );

      _currentUser = user;
      _setState(Data<AuthUser>(user));
    } catch (error) {
      _currentUser = null;

      _setState(Failure<AuthUser>(ApiErrorHandler.getMessage(error)));
    }
  }

  Future<void> signUp({required String email, required String password}) async {
    _successMessage = null;
    _currentUser = null;
    _setState(const Loading<AuthUser>());

    try {
      await _authRepository.signUp(email: email.trim(), password: password);

      // El registro requiere confirmar el correo electrónico.
      // No se considera que el usuario haya iniciado sesión.

      _currentUser = null;
      _successMessage = 'Registro recibido. Revisa tu correo electrónico para confirmar tu cuenta antes de iniciar sesión.';

      _setState(const Initial<AuthUser>());
    } catch (error) {
      _setState(Failure<AuthUser>(ApiErrorHandler.getMessage(error)));
    }
  }

  Future<void> restoreSession() async {
    _isSessionChecked = false;
    _setState(const Loading<AuthUser>());

    try {
      final user = await _authRepository.restoreSession();

      _currentUser = user;
      _isSessionChecked = true;

      if (user != null) {
        _setState(Data<AuthUser>(user));
      } else {
        _setState(const Initial<AuthUser>());
      }
    } catch (error) {
      // Un error de conexión no significa necesariamente
      // que la sesión haya expirado.
      _currentUser = null;
      _isSessionChecked = false;

      _setState(
        Failure<AuthUser>(
          ApiErrorHandler.getMessage(error),
        ),
      );
    }
  }

  Future<void> signOut() async {
    _setState(const Loading<AuthUser>());

    try {
      await _authRepository.signOut();
    } catch (error) {
      // El repositorio intenta eliminar los tokens locales
      // incluso si falla el cierre remoto.
      _currentUser = null;
      _successMessage = null;

      _setState(Failure<AuthUser>(ApiErrorHandler.getMessage(error)));
      return;
    }

    _currentUser = null;
    _successMessage = null;

    _setState(const Initial<AuthUser>());
  }
}
