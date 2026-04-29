import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../services/api/auth_service.dart';
import '../widgets/figma_primitives.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(authServiceProvider).register(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      if (!mounted) return;
      context.go('/app');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_messageFromError(error))),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _messageFromError(Object error) {
    if (error is AuthApiException) {
      if (error.message == 'Email already registered') {
        return 'Email is already registered';
      }
      return error.message;
    }

    final text = error.toString();
    if (text.contains('already registered')) {
      return 'Email is already registered';
    }
    if (text.contains('SocketException') || text.contains('connection')) {
      return 'Cannot connect to server. Check backend URL and server status.';
    }
    return 'Register failed. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    return FigmaGradientScaffold(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 36, bottom: 32),
        child: Center(
          child: Column(
            children: [
              const FigmaLogoPlaceholder(),
              const SizedBox(height: 16),
              FigmaPanelCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Text('Sign Up',
                          style: TextStyle(
                              fontSize: 38, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 20),
                      _AuthField(
                        icon: Icons.person_rounded,
                        hint: 'Name',
                        controller: _nameController,
                        enabled: !_isLoading,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Name is required';
                          }
                          if (value.trim().length < 2) {
                            return 'Name must be at least 2 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _AuthField(
                        icon: Icons.email_rounded,
                        hint: 'Email',
                        controller: _emailController,
                        enabled: !_isLoading,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email is required';
                          }
                          if (!value.contains('@')) {
                            return 'Email is not valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _AuthField(
                        icon: Icons.lock_rounded,
                        hint: 'Password',
                        obscure: true,
                        controller: _passwordController,
                        enabled: !_isLoading,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password is required';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: 100,
                        height: 37,
                        child: FilledButton(
                          onPressed: _isLoading ? null : _submit,
                          child: _isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Sign Up'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.icon,
    required this.hint,
    required this.controller,
    required this.enabled,
    this.validator,
    this.obscure = false,
  });

  final IconData icon;
  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final String? Function(String?)? validator;
  final bool obscure;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 37,
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        obscureText: obscure,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 18),
          hintText: hint,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          filled: true,
          fillColor: const Color(0xFFF8F8F8),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }
}
