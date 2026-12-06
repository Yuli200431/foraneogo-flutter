import 'package:flutter/foundation.dart';

import '../../../../core/utils/ui_state.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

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

  bool _isSigningOut = false;

  bool get isSigningOut => _isSigningOut;

  void _setState(UiState<AuthUser> newState) {
    _state = newState;
    notifyListeners();
  }

  void clearSuccessMessage() {
    _successMessage = null;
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
      final user = await _authRepository.signUp(
        email: email.trim(),
        password: password,
      );

      // El registro no autentica automáticamente al usuario.
      _currentUser = null;

      if (user != null) {
        _successMessage =
            '¡Cuenta creada correctamente! '
            'Ahora puedes iniciar sesión con tu correo '
            'electrónico y contraseña.';
      } else {
        _successMessage =
            'Solicitud de registro recibida. '
            'Si se requiere confirmar tu correo electrónico, '
            'revisa tu bandeja de entrada antes de iniciar sesión.';
      }

      _setState(const Initial<AuthUser>());
    } catch (error) {
      _currentUser = null;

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
      _currentUser = null;
      _isSessionChecked = false;

      _setState(Failure<AuthUser>(ApiErrorHandler.getMessage(error)));
    }
  }

  void onSessionExpired() {
    // La sesión ya no es válida.
    _currentUser = null;
    _successMessage = null;
    _isSessionChecked = true;

    // Notificar a GoRouter para regresar al login.
    _setState(const Initial<AuthUser>());
  }

  Future<void> signOut() async {
    if (_isSigningOut) return;

    _isSigningOut = true;
    _setState(const Loading<AuthUser>());

    try {
      await _authRepository.signOut();

      _currentUser = null;
      _successMessage = null;

      _setState(const Initial<AuthUser>());
    } catch (error) {
      _currentUser = null;
      _successMessage = null;

      _setState(Failure<AuthUser>(ApiErrorHandler.getMessage(error)));
    } finally {
      _isSigningOut = false;
      notifyListeners();
    }
  }
}
