import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/ui_state.dart';
import '../../domain/entities/alojamiento.dart';
import '../../domain/entities/sector.dart';
import '../viewmodels/alojamiento_view_model.dart';
import '../viewmodels/sector_view_model.dart';

class CatalogScreen extends StatefulWidget {
  final Future<void> Function() onSignOut;

  const CatalogScreen({required this.onSignOut, super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SectorViewModel>().loadSectores();
      context.read<AlojamientoViewModel>().loadAlojamientos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ForáneoGO'),
        actions: [
          IconButton(
            tooltip: 'Mis seguimientos',
            icon: const Icon(Icons.assignment_outlined),
            onPressed: () => context.push('/seguimientos'),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: widget.onSignOut,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                onChanged: context.read<AlojamientoViewModel>().setQuery,
                decoration: const InputDecoration(
                  labelText: 'Buscar alojamiento',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            _SectorFilters(
              onRetry: context.read<SectorViewModel>().loadSectores,
            ),
            Expanded(
              child: Consumer2<SectorViewModel, AlojamientoViewModel>(
                builder: (context, sectorViewModel, alojamientoViewModel, _) {
                  final sectorState = sectorViewModel.state;
                  final alojamientoState = alojamientoViewModel.state;

                  if (sectorState is Loading<List<Sector>> ||
                      alojamientoState is Loading<List<Alojamiento>> ||
                      sectorState is Initial<List<Sector>> ||
                      alojamientoState is Initial<List<Alojamiento>>) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (sectorState is Failure<List<Sector>>) {
                    return _LoadError(
                      message: sectorState.message,
                      onRetry: sectorViewModel.loadSectores,
                    );
                  }

                  if (alojamientoState is Failure<List<Alojamiento>>) {
                    return _LoadError(
                      message: alojamientoState.message,
                      onRetry: alojamientoViewModel.loadAlojamientos,
                    );
                  }

                  if (sectorState is Empty<List<Sector>>) {
                    return const _EmptyMessage(
                      message: 'Aún no hay sectores disponibles.',
                    );
                  }

                  if (alojamientoState is Empty<List<Alojamiento>>) {
                    return const _EmptyMessage(
                      message: 'Aún no hay alojamientos disponibles.',
                    );
                  }

                  final sectores = (sectorState as Data<List<Sector>>).data;
                  final alojamientos =
                      alojamientoViewModel.filteredAlojamientos;
                  if (alojamientos.isEmpty) {
                    return _EmptyMessage(
                      message: 'No encontramos alojamientos con esos filtros.',
                      actionLabel: 'Limpiar filtros',
                      onAction: alojamientoViewModel.clearFilters,
                    );
                  }

                  final sectoresPorId = {
                    for (final sector in sectores) sector.id: sector.nombre,
                  };

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: alojamientos.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final alojamiento = alojamientos[index];
                      return _AlojamientoCard(
                        alojamiento: alojamiento,
                        sectorName:
                            sectoresPorId[alojamiento.sectorId] ??
                            'Sector no disponible',
                        onTap: () =>
                            context.push('/alojamiento/${alojamiento.id}'),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectorFilters extends StatelessWidget {
  final Future<void> Function() onRetry;

  const _SectorFilters({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Consumer<SectorViewModel>(
      builder: (context, viewModel, _) {
        final state = viewModel.state;
        if (state is! Data<List<Sector>>) {
          return const SizedBox(height: 8);
        }

        return Consumer<AlojamientoViewModel>(
          builder: (context, alojamientoViewModel, _) {
            return SizedBox(
              height: 56,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Todos'),
                      selected: alojamientoViewModel.selectedSectorId == null,
                      onSelected: (_) =>
                          alojamientoViewModel.setSelectedSector(null),
                    ),
                  ),
                  for (final sector in state.data)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(sector.nombre),
                        selected:
                            alojamientoViewModel.selectedSectorId == sector.id,
                        onSelected: (_) =>
                            alojamientoViewModel.setSelectedSector(sector.id),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _AlojamientoCard extends StatelessWidget {
  final Alojamiento alojamiento;
  final String sectorName;
  final VoidCallback onTap;

  const _AlojamientoCard({
    required this.alojamiento,
    required this.sectorName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (alojamiento.imagenUrl != null &&
                alojamiento.imagenUrl!.isNotEmpty)
              Image.network(
                alojamiento.imagenUrl!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _ImagePlaceholder(),
              )
            else
              const _ImagePlaceholder(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alojamiento.titulo,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text('$sectorName · ${alojamiento.tipo}'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 18, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(alojamiento.calificacion.toStringAsFixed(1)),
                      const Spacer(),
                      Text(
                        '\$${alojamiento.precioMensual.toStringAsFixed(2)} / mes',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 180,
      width: double.infinity,
      child: ColoredBox(
        color: Color(0xFFE2E8E5),
        child: Icon(Icons.home_work_outlined, size: 56),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _LoadError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyMessage({required this.message, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
