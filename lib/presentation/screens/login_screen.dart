import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../services/api/auth_service.dart';
import '../widgets/figma_primitives.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email and password are required')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authServiceProvider).login(
            email: email,
            password: password,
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
      if (error.message == 'Invalid credentials') {
        return 'Invalid email or password';
      }
      return error.message;
    }

    final text = error.toString();
    if (text.contains('Invalid credentials')) {
      return 'Invalid email or password';
    }
    if (text.contains('SocketException') || text.contains('connection')) {
      return 'Cannot connect to server. Check backend URL and server status.';
    }
    return 'Login failed. Please try again.';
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
                child: Column(
                  children: [
                    const Text('Sign In',
                        style: TextStyle(
                            fontSize: 38, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 20),
                    _AuthField(
                      icon: Icons.email_rounded,
                      hint: 'Email',
                      controller: _emailController,
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 12),
                    _AuthField(
                      icon: Icons.lock_rounded,
                      hint: 'Password',
                      obscure: true,
                      controller: _passwordController,
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _isLoading ? null : () {},
                        child: const Text('Forgot Password ?'),
                      ),
                    ),
                    const SizedBox(height: 8),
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
                            : const Text('Sign In'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed:
                          _isLoading ? null : () => context.go('/register'),
                      child: const Text("Don’t have an account? Sign Up"),
                    ),
                  ],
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
    this.obscure = false,
  });

  final IconData icon;
  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final bool obscure;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 37,
      child: TextField(
        controller: controller,
        enabled: enabled,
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
