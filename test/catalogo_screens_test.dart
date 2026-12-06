import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:foraneogo_flutter/features/catalogo/domain/entities/alojamiento.dart';
import 'package:foraneogo_flutter/features/catalogo/domain/entities/sector.dart';
import 'package:foraneogo_flutter/features/catalogo/domain/repositories/alojamiento_repository.dart';
import 'package:foraneogo_flutter/features/catalogo/domain/repositories/sector_repository.dart';
import 'package:foraneogo_flutter/features/catalogo/presentation/screens/alojamiento_detail_screen.dart';
import 'package:foraneogo_flutter/features/catalogo/presentation/screens/catalog_screen.dart';
import 'package:foraneogo_flutter/features/catalogo/presentation/viewmodels/alojamiento_view_model.dart';
import 'package:foraneogo_flutter/features/catalogo/presentation/viewmodels/sector_view_model.dart';

class FakeSectorRepository implements SectorRepository {
  final List<Sector> sectores = [
    Sector(id: 1, nombre: 'Centro', createdAt: DateTime(2026)),
    Sector(id: 2, nombre: 'Norte', createdAt: DateTime(2026)),
  ];

  @override
  Future<List<Sector>> getSectores() async => sectores;

  @override
  Future<Sector?> getSectorById(int id) async {
    final matches = sectores.where((sector) => sector.id == id);
    return matches.isEmpty ? null : matches.first;
  }
}

class FakeAlojamientoRepository implements AlojamientoRepository {
  final List<Alojamiento> alojamientos = [
    _alojamiento(1, 'Habitación Centro', 1),
    _alojamiento(2, 'Suite Norte', 2),
  ];

  @override
  Future<List<Alojamiento>> getAlojamientos() async => alojamientos;

  @override
  Future<Alojamiento?> getAlojamientoById(int id) async {
    final matches = alojamientos.where((item) => item.id == id);
    return matches.isEmpty ? null : matches.first;
  }

  @override
  Future<List<Alojamiento>> getAlojamientosBySector(int sectorId) async =>
      alojamientos.where((item) => item.sectorId == sectorId).toList();
}

Alojamiento _alojamiento(int id, String titulo, int sectorId) {
  return Alojamiento(
    id: id,
    titulo: titulo,
    tipo: 'Habitación',
    precioMensual: 250,
    habitaciones: 1,
    sectorId: sectorId,
    direccion: 'Av. Principal',
    tieneWifi: true,
    tieneAgua: true,
    tieneLuz: true,
    lavanderia: false,
    amoblado: true,
    descripcion: 'Alojamiento para pruebas',
    telefonoPropietario: '0991234567',
    whatsappPropietario: '593991234567',
    calificacion: 4.5,
    createdAt: DateTime(2026),
  );
}

void main() {
  late SectorViewModel sectorViewModel;
  late AlojamientoViewModel alojamientoViewModel;
  late GoRouter router;

  Future<void> pumpApp(WidgetTester tester) async {
    sectorViewModel = SectorViewModel(FakeSectorRepository());
    alojamientoViewModel = AlojamientoViewModel(FakeAlojamientoRepository());
    router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => CatalogScreen(onSignOut: () async {}),
        ),
        GoRoute(
          path: '/alojamiento/:id',
          builder: (_, state) => AlojamientoDetailScreen(
            alojamientoId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: '/seguimientos',
          builder: (_, state) => Scaffold(
            body: Text(
              'Seguimiento ${state.uri.queryParameters['alojamientoId']} '
              '${state.uri.queryParameters['sectorId']}',
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SectorViewModel>.value(value: sectorViewModel),
          ChangeNotifierProvider<AlojamientoViewModel>.value(
            value: alojamientoViewModel,
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
  }

  tearDown(() {
    router.dispose();
    sectorViewModel.dispose();
    alojamientoViewModel.dispose();
  });

  testWidgets('el catálogo filtra alojamientos por sector y texto', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('Habitación Centro'), findsOneWidget);
    expect(find.text('Suite Norte'), findsOneWidget);

    await tester.tap(find.text('Norte'));
    await tester.pumpAndSettle();
    expect(find.text('Suite Norte'), findsOneWidget);
    expect(find.text('Habitación Centro'), findsNothing);

    await tester.enterText(find.byType(TextField), 'suite');
    await tester.pumpAndSettle();
    expect(find.text('Suite Norte'), findsOneWidget);
  });

  testWidgets('el detalle muestra datos y lleva a seguimiento con sus IDs', (
    tester,
  ) async {
    await pumpApp(tester);
    router.go('/alojamiento/1');
    await tester.pumpAndSettle();

    expect(find.text('Habitación Centro'), findsOneWidget);
    expect(find.text('Av. Principal'), findsOneWidget);
    expect(find.text('Centro'), findsOneWidget);

    final followUpButton = find.text('Registrar seguimiento');
    await tester.ensureVisible(followUpButton);
    await tester.pumpAndSettle();
    await tester.tap(followUpButton);
    await tester.pumpAndSettle();
    expect(find.text('Seguimiento 1 1'), findsOneWidget);
  });
}
