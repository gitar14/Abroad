import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../services/api/auth_service.dart';
import '../widgets/figma_primitives.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _biometricEnabled = false;
  bool _isSubmitting = false;
  AuthUser? _user;
  final _kritikController = TextEditingController();
  final _saranController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _kritikController.dispose();
    _saranController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await ref.read(tokenStorageProvider).clearToken();
    ref.invalidate(authStateProvider);
    if (mounted) context.go('/login');
  }

  Future<void> _loadProfile() async {
    final enabled = await ref.read(biometricServiceProvider).isEnabled();
    AuthUser? user;
    try {
      user = await ref.read(authServiceProvider).me();
    } catch (_) {
      user = null;
    }
    if (!mounted) return;
    setState(() {
      _biometricEnabled = enabled;
      _user = user;
    });
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value) {
      final success = await ref.read(biometricServiceProvider).authenticate();
      if (!mounted) return;
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Biometric setup cancelled.')),
        );
        return;
      }
    }
    await ref.read(biometricServiceProvider).setEnabled(value);
    setState(() => _biometricEnabled = value);
  }

  Future<void> _submitFeedback() async {
    final kritik = _kritikController.text.trim();
    final saran = _saranController.text.trim();
    if (kritik.isEmpty || saran.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi kritik dan saran dulu.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(authServiceProvider)
          .submitFeedback(kritik: kritik, saran: saran);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saran & Kesan TPM berhasil dikirim.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal kirim feedback: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
    _kritikController.clear();
    _saranController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return FigmaGradientScaffold(
      showTopCircle: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          const AbroadPageHeader(
              title: 'Profile',
              subtitle: 'Account, biometric login, and TPM feedback'),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(22)),
            child: Row(
              children: [
                const CircleAvatar(
                    radius: 32,
                    backgroundColor: Color(0xFFD9ECFF),
                    child:
                        Icon(Icons.person, size: 32, color: Color(0xFF3D82E6))),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_user?.name ?? 'Study Abroad User',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(_user?.email ?? 'Loading profile...',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF567184))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FigmaSectionCard(
            title: 'Biometric Login',
            subtitle: 'Use fingerprint or face unlock for quick sign in.',
            trailing:
                Switch(value: _biometricEnabled, onChanged: _toggleBiometric),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFD9ECFF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFB8DCF7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Saran & Kesan TPM',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(
                  controller: _kritikController,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Kritik'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _saranController,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Saran'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isSubmitting ? null : _submitFeedback,
                    icon: const Icon(Icons.send_outlined),
                    label:
                        Text(_isSubmitting ? 'Mengirim...' : 'Kirim Feedback'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: FilledButton.tonalIcon(
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout',
                  style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}
