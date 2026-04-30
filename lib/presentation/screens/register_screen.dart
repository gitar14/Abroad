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
  bool _obscurePassword = true;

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
      await ref.read(tokenStorageProvider).clearToken();
      ref.invalidate(authStateProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Register success. Please login to start a session.')),
      );
      context.go('/login');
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
        padding: const EdgeInsets.fromLTRB(20, 46, 20, 32),
        child: Center(
          child: Column(
            children: [
              const FigmaLogoPlaceholder(width: 218, height: 100),
              const SizedBox(height: 20),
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
                        obscure: _obscurePassword,
                        controller: _passwordController,
                        enabled: !_isLoading,
                        suffix: IconButton(
                          onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword),
                          icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              size: 18),
                        ),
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
                                      strokeWidth: 2, color: Color(0xFF3D82E6)),
                                )
                              : const Text('Sign Up'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed:
                            _isLoading ? null : () => context.go('/login'),
                        child: const Text('Already have an account? Sign In'),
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
    this.suffix,
  });

  final IconData icon;
  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final String? Function(String?)? validator;
  final bool obscure;
  final Widget? suffix;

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
          suffixIcon: suffix,
          hintText: hint,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.58),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }
}
