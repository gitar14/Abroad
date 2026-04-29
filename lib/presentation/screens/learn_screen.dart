import 'package:flutter/material.dart';
import '../widgets/figma_primitives.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: const [
          Text('Learn English', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          SizedBox(height: 14),
          _ModuleCard(title: 'Reading', icon: Icons.chrome_reader_mode_outlined),
          _ModuleCard(title: 'Listening', icon: Icons.headphones_outlined),
          _ModuleCard(title: 'Writing AI Feedback', icon: Icons.rate_review_outlined),
          _ModuleCard(title: 'Speaking AI Feedback', icon: Icons.mic_none_rounded),
          _ModuleCard(title: 'Grammar Quiz', icon: Icons.quiz_outlined),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.title, required this.icon});
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return FigmaSectionCard(
      title: title,
      subtitle: 'Practice and track progress in SQLite.',
      trailing: Icon(icon, size: 20, color: const Color(0xFF0E79C9)),
    );
  }
}

