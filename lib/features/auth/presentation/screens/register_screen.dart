import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../viewmodels/auth_view_model.dart';
import '../../../../core/utils/ui_state.dart';
import '../../domain/entities/auth_user.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register(AuthViewModel authViewModel) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    await authViewModel.signUp(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;

    final message = authViewModel.successMessage;

    if (message == null) {
      return;
    }

    final accountCreated = message.startsWith('¡Cuenta creada correctamente!');

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            icon: Icon(
              accountCreated ? Icons.check_circle_outline : Icons.info_outline,
              size: 56,
              color: Theme.of(dialogContext).colorScheme.primary,
            ),
            title: Text(
              accountCreated
                  ? '¡Cuenta creada correctamente!'
                  : 'Registro recibido',
              textAlign: TextAlign.center,
            ),
            content: Text(
              accountCreated
                  ? 'Tu registro se ha realizado con éxito. '
                        'Ahora puedes iniciar sesión con tu '
                        'correo electrónico y contraseña.'
                  : message,
              textAlign: TextAlign.center,
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Aceptar'),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) return;

    authViewModel.clearSuccessMessage();

    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.person_add_outlined, size: 72),
                const SizedBox(height: 16),
                Text(
                  'Regístrate en ForáneoGO',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Crea una cuenta para consultar alojamientos.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Correo electrónico',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final email = value?.trim() ?? '';

                          if (email.isEmpty) {
                            return 'Ingresa tu correo electrónico';
                          }

                          final emailRegex = RegExp(
                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                          );

                          if (!emailRegex.hasMatch(email)) {
                            return 'Ingresa un correo válido';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: Icon(Icons.lock_outline),
                          border: OutlineInputBorder(),
                          helperText:
                              'Mínimo 8 caracteres, mayúscula, '
                              'minúscula y número',
                          helperMaxLines: 2,
                        ),
                        validator: (value) {
                          final password = value ?? '';

                          if (password.isEmpty) {
                            return 'Ingresa una contraseña';
                          }

                          if (password.length < 8) {
                            return 'Debe tener al menos 8 caracteres';
                          }

                          if (!RegExp(r'[A-Z]').hasMatch(password)) {
                            return 'Debe incluir una letra mayúscula';
                          }

                          if (!RegExp(r'[a-z]').hasMatch(password)) {
                            return 'Debe incluir una letra minúscula';
                          }

                          if (!RegExp(r'[0-9]').hasMatch(password)) {
                            return 'Debe incluir al menos un número';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Confirmar contraseña',
                          prefixIcon: Icon(Icons.lock_reset_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final confirmation = value ?? '';

                          if (confirmation.isEmpty) {
                            return 'Confirma tu contraseña';
                          }

                          if (confirmation != _passwordController.text) {
                            return 'Las contraseñas no coinciden';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      Consumer<AuthViewModel>(
                        builder: (context, authViewModel, child) {
                          final isLoading =
                              authViewModel.state is Loading<AuthUser>;

                          return Column(
                            children: [
                              if (authViewModel.state case Failure<AuthUser>(
                                :final message,
                              ))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Text(
                                    message,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .error,
                                    ),
                                  ),
                                ),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: isLoading
                                      ? null
                                      : () => _register(authViewModel),
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text('Crear cuenta'),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
