import 'package:flutter/material.dart';
import '../widgets/figma_primitives.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          const Text('Profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: const [
                CircleAvatar(radius: 28, child: Icon(Icons.person, size: 28)),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kak Gem', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      SizedBox(height: 4),
                      Text('gem@gmail.com', style: TextStyle(fontSize: 12)),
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
            trailing: Switch(value: true, onChanged: _noop),
          ),
          const FigmaSectionCard(
            title: 'Saran & Kesan TPM',
            subtitle: 'Submit feedback to improve this final project app.',
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: FilledButton.tonal(
              onPressed: _noopVoid,
              style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Logout', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  static void _noop(bool _) {}
  static void _noopVoid() {}
}

