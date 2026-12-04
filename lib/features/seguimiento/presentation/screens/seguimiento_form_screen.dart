import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/seguimiento.dart';
import '../viewmodels/seguimiento_view_model.dart';

class SeguimientoFormScreen extends StatefulWidget {
  final int alojamientoId;
  final int sectorId;
  final Seguimiento? seguimiento;

  const SeguimientoFormScreen({
    super.key,
    required this.alojamientoId,
    required this.sectorId,
    this.seguimiento,
  });

  @override
  State<SeguimientoFormScreen> createState() => _SeguimientoFormScreenState();
}

class _SeguimientoFormScreenState extends State<SeguimientoFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _notasController;
  late String _estado;
  late bool _esFavorito;
  DateTime? _fechaCita;

  bool get _esEdicion => widget.seguimiento != null;

  @override
  void initState() {
    super.initState();

    final seguimiento = widget.seguimiento;

    _notasController = TextEditingController(text: seguimiento?.notas ?? '');

    _estado = seguimiento?.estado ?? 'PENDIENTE';
    _esFavorito = seguimiento?.esFavorito ?? false;
    _fechaCita = seguimiento?.fechaCita?.toLocal();
  }

  @override
  void dispose() {
    _notasController.dispose();
    super.dispose();
  }

  String _nombreEstado(String estado) {
    switch (estado) {
      case 'PENDIENTE':
        return 'Pendiente';
      case 'CONTACTADO':
        return 'Contactado';
      case 'PENDIENTE_VISITA':
        return 'Pendiente de visita';
      case 'DESCARTADO':
        return 'Descartado';
      default:
        return estado;
    }
  }

  Future<void> _seleccionarFecha() async {
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);

    final inicial = _fechaCita != null && !_fechaCita!.isBefore(hoy)
        ? _fechaCita!
        : hoy;

    final fecha = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: hoy,
      lastDate: DateTime(2100),
    );

    if (fecha == null || !mounted) return;

    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_fechaCita ?? ahora),
    );

    if (hora == null || !mounted) return;

    final cita = DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
      hora.hour,
      hora.minute,
    );

    if (cita.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una fecha y hora futura')),
      );
      return;
    }

    setState(() {
      _fechaCita = cita;
    });
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<SeguimientoViewModel>();

    bool resultado;

    if (_esEdicion) {
      resultado = await vm.actualizarSeguimiento(
        id: widget.seguimiento!.id,
        estado: _estado,
        notas: _notasController.text,
        esFavorito: _esFavorito,
        fechaCita: _fechaCita,
      );
    } else {
      resultado = await vm.crearSeguimiento(
        alojamientoId: widget.alojamientoId,
        sectorId: widget.sectorId,
        estado: _estado,
        notas: _notasController.text,
        esFavorito: _esFavorito,
        fechaCita: _fechaCita,
      );
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          resultado
              ? 'Seguimiento guardado correctamente'
              : vm.errorMessage ?? 'No se pudo guardar',
        ),
      ),
    );

    if (resultado) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SeguimientoViewModel>();

    final localizations = MaterialLocalizations.of(context);

    final textoFecha = _fechaCita == null
        ? 'Sin cita programada'
        : '${localizations.formatMediumDate(_fechaCita!)} '
              '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(_fechaCita!))}';

    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar seguimiento' : 'Nuevo seguimiento'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Gestiona tu alojamiento',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text('Registra tus avances y organiza tus visitas.'),
                    const SizedBox(height: 24),

                    DropdownButtonFormField<String>(
                      initialValue: _estado,
                      decoration: const InputDecoration(
                        labelText: 'Estado del seguimiento',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      items: Seguimiento.estados.map((estado) {
                        return DropdownMenuItem(
                          value: estado,
                          child: Text(_nombreEstado(estado)),
                        );
                      }).toList(),
                      onChanged: vm.isSaving
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _estado = value);
                              }
                            },
                      validator: (value) {
                        if (value == null) {
                          return 'Selecciona un estado';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _notasController,
                      enabled: !vm.isSaving,
                      maxLines: 5,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        labelText: 'Notas',
                        hintText: 'Escribe tus observaciones...',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if ((value?.length ?? 0) > 500) {
                          return 'Máximo 500 caracteres';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    Card(
                      child: SwitchListTile(
                        title: const Text('Marcar como favorito'),
                        secondary: Icon(
                          _esFavorito ? Icons.favorite : Icons.favorite_border,
                          color: _esFavorito ? Colors.red : null,
                        ),
                        value: _esFavorito,
                        onChanged: vm.isSaving
                            ? null
                            : (value) {
                                setState(() => _esFavorito = value);
                              },
                      ),
                    ),

                    const SizedBox(height: 12),

                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.calendar_month),
                        title: const Text('Fecha de visita'),
                        subtitle: Text(textoFecha),
                        onTap: vm.isSaving ? null : _seleccionarFecha,
                        trailing: _fechaCita == null
                            ? const Icon(Icons.add)
                            : IconButton(
                                tooltip: 'Eliminar cita',
                                onPressed: vm.isSaving
                                    ? null
                                    : () {
                                        setState(() {
                                          _fechaCita = null;
                                        });
                                      },
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    FilledButton.icon(
                      onPressed: vm.isSaving ? null : _guardar,
                      icon: vm.isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        vm.isSaving ? 'Guardando...' : 'Guardar seguimiento',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
