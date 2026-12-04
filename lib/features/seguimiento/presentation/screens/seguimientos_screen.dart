import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/ui_state.dart';
import '../../../catalogo/domain/entities/alojamiento.dart';
import '../../../catalogo/domain/entities/sector.dart';
import '../../../catalogo/presentation/viewmodels/alojamiento_view_model.dart';
import '../../../catalogo/presentation/viewmodels/sector_view_model.dart';
import '../../domain/entities/seguimiento.dart';
import '../viewmodels/seguimiento_view_model.dart';
import 'seguimiento_form_screen.dart';

class SeguimientosScreen extends StatefulWidget {
  const SeguimientosScreen({super.key});

  @override
  State<SeguimientosScreen> createState() => _SeguimientosScreenState();
}

class _SeguimientosScreenState extends State<SeguimientosScreen> {
  bool _soloFavoritos = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final alojamientos = context.read<AlojamientoViewModel>();
      final sectores = context.read<SectorViewModel>();
      if (alojamientos.state is Initial<List<Alojamiento>> ||
          alojamientos.state is Failure<List<Alojamiento>>) {
        alojamientos.loadAlojamientos();
      }
      if (sectores.state is Initial<List<Sector>> ||
          sectores.state is Failure<List<Sector>>) {
        sectores.loadSectores();
      }
      context.read<SeguimientoViewModel>().loadSeguimientos();
    });
  }

  void _editar(Seguimiento seguimiento) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SeguimientoFormScreen(
          alojamientoId: seguimiento.alojamientoId,
          sectorId: seguimiento.sectorId,
          seguimiento: seguimiento,
        ),
      ),
    );
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> _eliminar(Seguimiento seguimiento) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar seguimiento'),
        content: const Text('¿Estás seguro de eliminar este registro?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    final vm = context.read<SeguimientoViewModel>();

    final resultado = await vm.eliminarSeguimiento(seguimiento.id);

    if (!mounted) return;

    _mostrarMensaje(
      resultado
          ? 'Seguimiento eliminado correctamente'
          : vm.errorMessage ?? 'No se pudo eliminar',
    );
  }

  Future<void> _cambiarFavorito(Seguimiento seguimiento) async {
    final vm = context.read<SeguimientoViewModel>();

    final resultado = await vm.toggleFavorito(seguimiento);

    if (!mounted) return;

    _mostrarMensaje(
      resultado
          ? seguimiento.esFavorito
                ? 'Eliminado de favoritos'
                : 'Agregado a favoritos'
          : vm.errorMessage ?? 'No se pudo actualizar',
    );
  }

  Widget _contenido(SeguimientoViewModel vm) {
    final state = vm.state;
    final alojamientoState = context.watch<AlojamientoViewModel>().state;
    final sectorState = context.watch<SectorViewModel>().state;
    final titulos = <int, String>{
      if (alojamientoState is Data<List<Alojamiento>>)
        for (final alojamiento in alojamientoState.data)
          alojamiento.id: alojamiento.titulo,
    };
    final nombres = <int, String>{
      if (sectorState is Data<List<Sector>>)
        for (final sector in sectorState.data) sector.id: sector.nombre,
    };

    if (state is Initial<List<Seguimiento>> ||
        state is Loading<List<Seguimiento>>) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is Failure<List<Seguimiento>>) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 64),
              const SizedBox(height: 16),
              Text(state.message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: vm.loadSeguimientos,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final registros = _soloFavoritos ? vm.favoritos : vm.seguimientos;

    if (registros.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _soloFavoritos
                    ? Icons.favorite_border
                    : Icons.assignment_outlined,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                _soloFavoritos
                    ? 'Todavía no tienes favoritos'
                    : 'Todavía no tienes seguimientos',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: vm.loadSeguimientos,
                child: const Text('Actualizar'),
              ),
              TextButton(
                onPressed: () => context.go('/'),
                child: const Text('Explorar alojamientos'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: vm.loadSeguimientos,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: registros.length,
        itemBuilder: (context, index) {
          final seguimiento = registros[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          titulos[seguimiento.alojamientoId] ??
                              'Alojamiento #${seguimiento.alojamientoId}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: seguimiento.esFavorito
                            ? 'Quitar de favoritos'
                            : 'Agregar a favoritos',
                        onPressed: vm.isSaving
                            ? null
                            : () => _cambiarFavorito(seguimiento),
                        icon: Icon(
                          seguimiento.esFavorito
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: seguimiento.esFavorito ? Colors.red : null,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    nombres[seguimiento.sectorId] ??
                        'Sector #${seguimiento.sectorId}',
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    avatar: const Icon(Icons.flag_outlined, size: 18),
                    label: Text(seguimiento.estado.replaceAll('_', ' ')),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    seguimiento.notas.isEmpty
                        ? 'Sin notas registradas'
                        : seguimiento.notas,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.calendar_month, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          seguimiento.fechaCita == null
                              ? 'Sin cita programada'
                              : DateFormat('dd/MM/yyyy HH:mm')
                                    .format(seguimiento.fechaCita!.toLocal()),
                        ),
                      ),
                    ],
                  ),
                  const Divider(),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: () => context.push(
                          '/alojamiento/${seguimiento.alojamientoId}',
                        ),
                        icon: const Icon(Icons.visibility),
                        label: const Text('Ver'),
                      ),
                      TextButton.icon(
                        onPressed: vm.isSaving
                            ? null
                            : () => _editar(seguimiento),
                        icon: const Icon(Icons.edit),
                        label: const Text('Editar'),
                      ),
                      TextButton.icon(
                        onPressed: vm.isSaving
                            ? null
                            : () => _eliminar(seguimiento),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Eliminar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SeguimientoViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis seguimientos'),
        actions: [
          IconButton(
            tooltip: 'Actualizar seguimientos',
            onPressed: vm.isSaving ? null : vm.loadSeguimientos,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    label: Text('Todos'),
                    icon: Icon(Icons.list),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Favoritos'),
                    icon: Icon(Icons.favorite_border),
                  ),
                ],
                selected: {_soloFavoritos},
                onSelectionChanged: (seleccion) {
                  setState(() {
                    _soloFavoritos = seleccion.first;
                  });
                },
              ),
            ),
            if (vm.isSaving) const LinearProgressIndicator(),
            Expanded(child: _contenido(vm)),
          ],
        ),
      ),
    );
  }
}
