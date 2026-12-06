import '../entities/auth_user.dart';

abstract class AuthRepository {
  Future<AuthUser> signIn({required String email, required String password});

  /// Registra una cuenta sin iniciar una sesión local.
  ///
  /// Devuelve el usuario si Supabase entrega una sesión
  /// durante el registro, pero no conserva sus tokens.
  ///
  /// Devuelve null si el registro requiere confirmación.
  Future<AuthUser?> signUp({required String email, required String password});

  Future<void> signOut();

  Future<AuthUser?> restoreSession();

  Future<AuthUser?> refreshSession();
}
