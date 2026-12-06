import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/viewmodels/auth_view_model.dart';
import '../utils/ui_state.dart';
import '../../features/auth/domain/entities/auth_user.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/catalogo/presentation/screens/alojamiento_detail_screen.dart';
import '../../features/catalogo/presentation/screens/catalog_screen.dart';

import '../../features/seguimiento/presentation/screens/seguimientos_screen.dart';
import '../../features/seguimiento/presentation/screens/seguimiento_form_screen.dart';

class AppRouter {
  AppRouter._();

  static GoRouter create(AuthViewModel authViewModel) {
    return GoRouter(
      initialLocation: '/login',
      refreshListenable: authViewModel,
      redirect: (context, state) {
        final path = state.matchedLocation;

        final isPublicRoute = path == '/login' || path == '/registro';

        final isAuthenticated = authViewModel.isAuthenticated;
        final isSessionChecked = authViewModel.isSessionChecked;

        // Mientras se verifica la sesión.
        if (!isSessionChecked) {
          if (path != '/verificando-sesion') {
            return '/verificando-sesion';
          }
          return null;
        }

        // Una vez comprobada la sesión.
        if (path == '/verificando-sesion') {
          return isAuthenticated ? '/' : '/login';
        }

        // Un usuario sin sesión debe iniciar sesión.
        if (!isAuthenticated && !isPublicRoute) {
          return '/login';
        }

        // Un usuario autenticado no necesita volver al login.
        if (isAuthenticated && isPublicRoute) {
          return '/';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/verificando-sesion',
          builder: (context, state) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ListenableBuilder(
                    listenable: authViewModel,
                    builder: (context, child) {
                      final authState = authViewModel.state;

                      if (authState is Failure<AuthUser>) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.wifi_off, size: 64),
                            const SizedBox(height: 16),
                            Text(
                              authState.message,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                authViewModel.restoreSession();
                              },
                              child: const Text('Reintentar'),
                            ),
                          ],
                        );
                      }

                      return const CircularProgressIndicator();
                    },
                  ),
                ),
              ),
            );
          },
        ),

        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),

        GoRoute(
          path: '/registro',
          builder: (context, state) => const RegisterScreen(),
        ),

        GoRoute(
          path: '/',
          builder: (context, state) =>
              CatalogScreen(onSignOut: authViewModel.signOut),
        ),

        GoRoute(
          path: '/alojamiento/:id',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '');

            if (id == null) {
              return const Scaffold(
                body: Center(
                  child: Text('El alojamiento solicitado no es válido.'),
                ),
              );
            }

            return AlojamientoDetailScreen(alojamientoId: id);
          },
        ),

        // Módulo de seguimientos.
        GoRoute(
          path: '/seguimientos',
          builder: (context, state) {
            final parametros = state.uri.queryParameters;

            final alojamientoId = int.tryParse(
              parametros['alojamientoId'] ?? '',
            );

            final sectorId = int.tryParse(parametros['sectorId'] ?? '');

            // Abrir el formulario desde el catálogo.
            if (parametros.containsKey('alojamientoId') ||
                parametros.containsKey('sectorId')) {
              if (alojamientoId == null ||
                  sectorId == null ||
                  alojamientoId <= 0 ||
                  sectorId <= 0) {
                return const Scaffold(
                  body: Center(
                    child: Text('Los datos del alojamiento no son válidos.'),
                  ),
                );
              }

              return SeguimientoFormScreen(
                alojamientoId: alojamientoId,
                sectorId: sectorId,
              );
            }

            // Abrir la bitácora de seguimientos.
            return const SeguimientosScreen();
          },
        ),
      ],
    );
  }
}
