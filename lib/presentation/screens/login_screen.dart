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
  bool _obscurePassword = true;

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
      final _ = await ref.refresh(authStateProvider.future);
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

  Future<void> _biometricLogin() async {
    if (_isLoading) return;

    final token = await ref.read(biometricServiceProvider).getSavedToken();
    if (token == null || token.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Aktifkan biometric login dari Profile setelah login email.')),
      );
      return;
    }

    final enabled = await ref.read(biometricServiceProvider).isEnabled();
    if (!enabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Enable biometric login from Profile first.')),
      );
      return;
    }

    final success = await ref.read(biometricServiceProvider).authenticate();
    if (!mounted) return;
    if (success) {
      await ref.read(tokenStorageProvider).restoreToken(token);
      final _ = await ref.refresh(authStateProvider.future);
      if (mounted) context.go('/app');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Biometric authentication cancelled.')),
      );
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
        padding: const EdgeInsets.fromLTRB(20, 46, 20, 32),
        child: Center(
          child: Column(
            children: [
              const FigmaLogoPlaceholder(width: 218, height: 100),
              const SizedBox(height: 20),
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
                                    strokeWidth: 2, color: Color(0xFF3D82E6)),
                              )
                            : const Text('Sign In'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _isLoading ? null : _biometricLogin,
                      icon: const Icon(Icons.fingerprint),
                      label: FutureBuilder<String?>(
                        future:
                            ref.read(biometricServiceProvider).getSavedEmail(),
                        builder: (context, snapshot) => Text(
                            snapshot.data == null
                                ? 'Biometric Login'
                                : 'Login as ${snapshot.data}'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed:
                          _isLoading ? null : () => context.go('/register'),
                      child: const Text("Don't have an account? Sign Up"),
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
    this.suffix,
  });

  final IconData icon;
  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final bool obscure;
  final Widget? suffix;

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
