import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../widgets/figma_primitives.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _biometricEnabled = true;
  final _kritikController = TextEditingController();
  final _saranController = TextEditingController();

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

  void _submitFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saran & Kesan TPM prepared for backend API.')),
    );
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
          const AbroadPageHeader(title: 'Profile', subtitle: 'Account, biometric login, and TPM feedback'),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.78), borderRadius: BorderRadius.circular(22)),
            child: const Row(
              children: [
                CircleAvatar(radius: 32, backgroundColor: Color(0xFFD9ECFF), child: Icon(Icons.person, size: 32, color: Color(0xFF3D82E6))),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kak Gem', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      SizedBox(height: 4),
                      Text('gem@gmail.com', style: TextStyle(fontSize: 12, color: Color(0xFF567184))),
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
            trailing: Switch(value: _biometricEnabled, onChanged: (value) => setState(() => _biometricEnabled = value)),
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
                const Text('Saran & Kesan TPM', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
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
                    onPressed: _submitFeedback,
                    icon: const Icon(Icons.send_outlined),
                    label: const Text('Kirim Feedback'),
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
              label: const Text('Logout', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}
