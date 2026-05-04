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
  bool _feedbackLoaded = false;
  AuthUser? _user;
  List<FeedbackEntry> _feedbackHistory = const [];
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
    await _loadFeedbackHistory();
  }

  Future<void> _loadFeedbackHistory() async {
    try {
      final history = await ref.read(authServiceProvider).getFeedbackHistory();
      if (mounted) {
        setState(() {
          _feedbackHistory = history;
          _feedbackLoaded = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _feedbackHistory = const [];
          _feedbackLoaded = true;
        });
      }
    }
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
      final token = await ref.read(tokenStorageProvider).getToken();
      final user = _user ?? await ref.read(authServiceProvider).me();
      if (token != null) {
        await ref.read(biometricServiceProvider).saveAccountSession(
              email: user.email,
              token: token,
            );
      }
    } else {
      await ref.read(biometricServiceProvider).clearSavedAccount();
    }
    setState(() => _biometricEnabled = value);
  }

  Future<void> _submitFeedback() async {
    final kritik = _kritikController.text.trim();
    final saran = _saranController.text.trim();
    if (kritik.isEmpty || saran.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in both feedback fields.')),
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
        const SnackBar(content: Text('TPM feedback submitted successfully.')),
      );
      await _loadFeedbackHistory();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit feedback: $error')),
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
          const Text('TPM Feedback History',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (!_feedbackLoaded)
            const Center(child: CircularProgressIndicator())
          else if (_feedbackHistory.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFB8DCF7)),
              ),
              child: const Text(
                'No feedback has been saved yet. Submit your feedback and it will appear here from the database.',
                style: TextStyle(fontSize: 12, color: Color(0xFF567184)),
              ),
            )
          else
            for (final item in _feedbackHistory)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFB8DCF7)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(item.createdAt,
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xFF567184))),
                        ),
                        Chip(
                          label: Text(item.status),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    Text('Critique: ${item.kritik}'),
                    const SizedBox(height: 4),
                    Text('Suggestion: ${item.saran}'),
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
                const Text('TPM Feedback',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(
                  controller: _kritikController,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Critique'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _saranController,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Suggestion'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isSubmitting ? null : _submitFeedback,
                    icon: const Icon(Icons.send_outlined),
                    label: Text(
                        _isSubmitting ? 'Submitting...' : 'Submit Feedback'),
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
