
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:foraneogo_flutter/core/routing/app_router.dart';
import 'package:foraneogo_flutter/features/auth/domain/entities/auth_user.dart';
import 'package:foraneogo_flutter/features/auth/domain/repositories/auth_repository.dart';
import 'package:foraneogo_flutter/features/auth/presentation/viewmodels/auth_view_model.dart';

import 'package:provider/provider.dart';

class FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<AuthUser?> refreshSession() async => null;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  testWidgets('Un usuario sin sesion no puede abrir el catalogo',
      (tester) async {
    final authViewModel = AuthViewModel(FakeAuthRepository());
    await authViewModel.restoreSession();

    final router = AppRouter.create(authViewModel);
    addTearDown(() {
      router.dispose();
      authViewModel.dispose();
    });

    router.go('/');

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthViewModel>.value(
        value: authViewModel,
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsWidgets);
    expect(find.text('Catálogo ForáneoGO'), findsNothing);
  });

  testWidgets('Un usuario sin sesion no puede abrir seguimientos',
      (tester) async {
    final authViewModel = AuthViewModel(FakeAuthRepository());
    await authViewModel.restoreSession();

    final router = AppRouter.create(authViewModel);
    addTearDown(() {
      router.dispose();
      authViewModel.dispose();
    });

    router.go('/seguimientos');

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthViewModel>.value(
        value: authViewModel,
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsWidgets);
    expect(find.text('Seguimientos'), findsNothing);
  });
}
