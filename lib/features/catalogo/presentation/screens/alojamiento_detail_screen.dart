import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/utils/ui_state.dart';
import '../../domain/entities/alojamiento.dart';
import '../../domain/entities/sector.dart';
import '../viewmodels/alojamiento_view_model.dart';
import '../viewmodels/sector_view_model.dart';

class AlojamientoDetailScreen extends StatefulWidget {
  final int alojamientoId;

  const AlojamientoDetailScreen({required this.alojamientoId, super.key});

  @override
  State<AlojamientoDetailScreen> createState() =>
      _AlojamientoDetailScreenState();
}

class _AlojamientoDetailScreenState extends State<AlojamientoDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AlojamientoViewModel>().loadAlojamientoById(
        widget.alojamientoId,
      );

      final sectorState = context.read<SectorViewModel>().state;
      if (sectorState is Initial<List<Sector>> ||
          sectorState is Failure<List<Sector>>) {
        context.read<SectorViewModel>().loadSectores();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del alojamiento')),
      body: Consumer<AlojamientoViewModel>(
        builder: (context, viewModel, _) {
          final state = viewModel.detailState;
          if (state is Loading<Alojamiento> || state is Initial<Alojamiento>) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is Failure<Alojamiento>) {
            return _DetailMessage(
              icon: Icons.cloud_off_outlined,
              message: state.message,
              actionLabel: 'Reintentar',
              onAction: () =>
                  viewModel.loadAlojamientoById(widget.alojamientoId),
            );
          }
          if (state is Empty<Alojamiento>) {
            return const _DetailMessage(
              icon: Icons.home_work_outlined,
              message: 'No encontramos este alojamiento.',
            );
          }

          final alojamiento = (state as Data<Alojamiento>).data;
          return _AlojamientoDetails(alojamiento: alojamiento);
        },
      ),
    );
  }
}

class _AlojamientoDetails extends StatelessWidget {
  final Alojamiento alojamiento;

  const _AlojamientoDetails({required this.alojamiento});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (alojamiento.imagenUrl != null && alojamiento.imagenUrl!.isNotEmpty)
          Image.network(
            alojamiento.imagenUrl!,
            height: 240,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const _DetailImagePlaceholder(),
          )
        else
          const _DetailImagePlaceholder(),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                alojamiento.titulo,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                '\$${alojamiento.precioMensual.toStringAsFixed(2)} al mes',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _DetailLine(
                icon: Icons.location_on_outlined,
                label: alojamiento.direccion,
              ),
              const SizedBox(height: 8),
              _SectorLine(sectorId: alojamiento.sectorId),
              const SizedBox(height: 16),
              Text(alojamiento.descripcion),
              const SizedBox(height: 20),
              Text('Servicios', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (alojamiento.tieneWifi) const _ServiceChip('Wi-Fi'),
                  if (alojamiento.tieneAgua) const _ServiceChip('Agua'),
                  if (alojamiento.tieneLuz) const _ServiceChip('Luz'),
                  if (alojamiento.lavanderia) const _ServiceChip('Lavandería'),
                  if (alojamiento.amoblado) const _ServiceChip('Amoblado'),
                  if (!alojamiento.tieneWifi &&
                      !alojamiento.tieneAgua &&
                      !alojamiento.tieneLuz &&
                      !alojamiento.lavanderia &&
                      !alojamiento.amoblado)
                    const Text('No se especificaron servicios.'),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: alojamiento.telefonoPropietario.trim().isEmpty
                          ? null
                          : () => _openContact(
                              context,
                              Uri(
                                scheme: 'tel',
                                path: alojamiento.telefonoPropietario,
                              ),
                              'No se pudo iniciar la llamada.',
                            ),
                      icon: const Icon(Icons.call_outlined),
                      label: const Text('Llamar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: alojamiento.whatsappPropietario.trim().isEmpty
                          ? null
                          : () => _openWhatsApp(context),
                      icon: const Icon(Icons.chat_outlined),
                      label: const Text('WhatsApp'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final location = Uri(
                      path: '/seguimientos',
                      queryParameters: {
                        'alojamientoId': alojamiento.id.toString(),
                        'sectorId': alojamiento.sectorId.toString(),
                      },
                    );
                    context.push(location.toString());
                  },
                  icon: const Icon(Icons.playlist_add),
                  label: const Text('Registrar seguimiento'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openWhatsApp(BuildContext context) async {
    final phone = alojamiento.whatsappPropietario.replaceAll(RegExp(r'\D'), '');
    if (phone.isEmpty) {
      _showContactError(context, 'El número de WhatsApp no es válido.');
      return;
    }

    final uri = Uri.https('wa.me', '/$phone', {
      'text': 'Hola, me interesa ${alojamiento.titulo}.',
    });
    await _openContact(context, uri, 'No se pudo abrir WhatsApp.');
  }

  Future<void> _openContact(
    BuildContext context,
    Uri uri,
    String errorMessage,
  ) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _showContactError(context, errorMessage);
      }
    } on PlatformException {
      if (context.mounted) {
        _showContactError(context, errorMessage);
      }
    }
  }

  void _showContactError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SectorLine extends StatelessWidget {
  final int sectorId;

  const _SectorLine({required this.sectorId});

  @override
  Widget build(BuildContext context) {
    return Consumer<SectorViewModel>(
      builder: (context, viewModel, _) {
        final state = viewModel.state;
        if (state is Loading<List<Sector>> || state is Initial<List<Sector>>) {
          return const _DetailLine(
            icon: Icons.map_outlined,
            label: 'Cargando sector...',
          );
        }
        if (state is Failure<List<Sector>>) {
          return Row(
            children: [
              const Icon(Icons.map_outlined),
              const SizedBox(width: 8),
              const Expanded(child: Text('No se pudo cargar el sector.')),
              TextButton(
                onPressed: viewModel.loadSectores,
                child: const Text('Reintentar'),
              ),
            ],
          );
        }
        if (state is Empty<List<Sector>>) {
          return const _DetailLine(
            icon: Icons.map_outlined,
            label: 'Sector no disponible',
          );
        }

        final sectores = (state as Data<List<Sector>>).data;
        final sector = sectores.where((item) => item.id == sectorId);
        return _DetailLine(
          icon: Icons.map_outlined,
          label: sector.isEmpty ? 'Sector no disponible' : sector.first.nombre,
        );
      },
    );
  }
}

class _DetailLine extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailLine({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Expanded(child: Text(label)),
      ],
    );
  }
}

class _ServiceChip extends StatelessWidget {
  final String label;

  const _ServiceChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: const Icon(Icons.check_circle_outline, size: 18),
      label: Text(label),
    );
  }
}

class _DetailImagePlaceholder extends StatelessWidget {
  const _DetailImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 240,
      width: double.infinity,
      child: ColoredBox(
        color: Color(0xFFE2E8E5),
        child: Icon(Icons.home_work_outlined, size: 64),
      ),
    );
  }
}

class _DetailMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _DetailMessage({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 12),
              ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
