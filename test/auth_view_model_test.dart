import 'package:flutter_test/flutter_test.dart';

import 'package:foraneogo_flutter/core/utils/ui_state.dart';
import 'package:foraneogo_flutter/features/auth/domain/entities/auth_user.dart';
import 'package:foraneogo_flutter/features/auth/domain/repositories/auth_repository.dart';
import 'package:foraneogo_flutter/features/auth/presentation/viewmodels/auth_view_model.dart';

import 'dart:async';

class FakeAuthRepository implements AuthRepository {
  AuthUser? registrationResult;
  bool shouldFail = false;
  int signOutCalls = 0;
  Completer<void>? signOutCompleter;

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
  }) async {
    if (shouldFail) {
      throw Exception('Error de registro');
    }

    return registrationResult;
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    return AuthUser(id: 'usuario-prueba', email: email);
  }

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<AuthUser?> refreshSession() async => null;

  @override
  Future<void> signOut() async {
    signOutCalls++;

    if (signOutCompleter != null) {
      await signOutCompleter!.future;
    }
  }
}

void main() {
  late FakeAuthRepository repository;
  late AuthViewModel viewModel;

  setUp(() async {
    repository = FakeAuthRepository();
    viewModel = AuthViewModel(repository);
    await viewModel.restoreSession();
  });

  tearDown(() {
    viewModel.dispose();
  });

  group('Registro de usuarios', () {
    test('Registro exitoso no autentica automáticamente', () async {
      repository.registrationResult = const AuthUser(
        id: 'usuario-prueba',
        email: 'prueba@example.com',
      );

      await viewModel.signUp(
        email: 'prueba@example.com',
        password: 'Prueba123',
      );

      expect(viewModel.isAuthenticated, isFalse);
      expect(viewModel.isSessionChecked, isTrue);
      expect(viewModel.currentUser, isNull);
      expect(viewModel.state, isA<Initial<AuthUser>>());

      expect(
        viewModel.successMessage,
        contains('¡Cuenta creada correctamente!'),
      );
    });

    test('Registro sin sesión informa sobre la confirmación', () async {
      repository.registrationResult = null;

      await viewModel.signUp(
        email: 'prueba@example.com',
        password: 'Prueba123',
      );

      expect(viewModel.isAuthenticated, isFalse);
      expect(viewModel.currentUser, isNull);
      expect(viewModel.state, isA<Initial<AuthUser>>());

      expect(
        viewModel.successMessage,
        contains('confirmar tu correo electrónico'),
      );
    });

    test('Registro fallido muestra un estado de error', () async {
      repository.shouldFail = true;

      await viewModel.signUp(
        email: 'prueba@example.com',
        password: 'Prueba123',
      );

      expect(viewModel.isAuthenticated, isFalse);
      expect(viewModel.currentUser, isNull);
      expect(viewModel.successMessage, isNull);
      expect(viewModel.state, isA<Failure<AuthUser>>());
    });

    test('El inicio de sesión manual autentica al usuario', () async {
      await viewModel.signIn(
        email: 'prueba@example.com',
        password: 'Prueba123',
      );

      expect(viewModel.isAuthenticated, isTrue);
      expect(viewModel.currentUser?.email, 'prueba@example.com');
      expect(viewModel.state, isA<Data<AuthUser>>());
      expect(viewModel.successMessage, isNull);
    });

    test('El mensaje de éxito puede limpiarse', () async {
      repository.registrationResult = const AuthUser(
        id: 'usuario-prueba',
        email: 'prueba@example.com',
      );

      await viewModel.signUp(
        email: 'prueba@example.com',
        password: 'Prueba123',
      );

      expect(viewModel.successMessage, isNotNull);

      viewModel.clearSuccessMessage();

      expect(viewModel.successMessage, isNull);
      expect(viewModel.isAuthenticated, isFalse);
    });
  });

  test('Dos cierres simultaneos ejecutan una sola solicitud', () async {
    await viewModel.signIn(email: 'prueba@example.com', password: 'Prueba123');

    repository.signOutCompleter = Completer<void>();

    final firstSignOut = viewModel.signOut();
    final secondSignOut = viewModel.signOut();

    expect(repository.signOutCalls, 1);
    expect(viewModel.isSigningOut, isTrue);

    repository.signOutCompleter!.complete();

    await Future.wait([firstSignOut, secondSignOut]);

    expect(repository.signOutCalls, 1);
    expect(viewModel.isSigningOut, isFalse);
    expect(viewModel.isAuthenticated, isFalse);
    expect(viewModel.state, isA<Initial<AuthUser>>());
  });

  test('La expiracion de sesion desautentica y notifica cambios', () async {
    await viewModel.signIn(email: 'prueba@example.com', password: 'Prueba123');

    expect(viewModel.isAuthenticated, isTrue);

    var notifications = 0;

    void listener() {
      notifications++;
    }

    viewModel.addListener(listener);

    try {
      viewModel.onSessionExpired();

      expect(viewModel.isAuthenticated, isFalse);
      expect(viewModel.currentUser, isNull);
      expect(viewModel.isSessionChecked, isTrue);
      expect(viewModel.state, isA<Initial<AuthUser>>());
      expect(notifications, 1);
    } finally {
      viewModel.removeListener(listener);
    }
  });
}
