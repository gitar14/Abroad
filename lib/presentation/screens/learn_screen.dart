import 'package:flutter/material.dart';
import '../widgets/figma_primitives.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FigmaGradientScaffold(
      showTopCircle: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: const [
          AbroadPageHeader(title: 'Learn English', subtitle: 'IELTS/TOEFL practice, mini game, and AI feedback'),
          SizedBox(height: 14),
          _QuizHero(),
          SizedBox(height: 14),
          _SkillGrid(),
          SizedBox(height: 14),
          FigmaSectionCard(
            title: 'Progress Tracking',
            subtitle: 'Reading, listening, writing, speaking scores, total points, and streak are saved locally.',
            trailing: Icon(Icons.storage_outlined, color: Color(0xFF3D82E6)),
          ),
        ],
      ),
    );
  }
}

class _QuizHero extends StatelessWidget {
  const _QuizHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Grammar Quiz', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                Text('Play grammar, vocabulary, and synonym rounds. Score goes to SQLite.'),
              ],
            ),
          ),
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(color: Color(0xFFD9ECFF), shape: BoxShape.circle),
            child: const Icon(Icons.quiz_outlined, size: 34, color: Color(0xFF3D82E6)),
          ),
        ],
      ),
    );
  }
}

class _SkillGrid extends StatelessWidget {
  const _SkillGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        _SkillCard(title: 'Reading', subtitle: 'Passage + questions', icon: Icons.chrome_reader_mode_outlined, progress: 0.68),
        _SkillCard(title: 'Listening', subtitle: 'Audio practice', icon: Icons.headphones_outlined, progress: 0.54),
        _SkillCard(title: 'Writing', subtitle: 'AI essay feedback', icon: Icons.rate_review_outlined, progress: 0.46),
        _SkillCard(title: 'Speaking', subtitle: 'Record + feedback', icon: Icons.mic_none_rounded, progress: 0.61),
      ],
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.progress,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFD9ECFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFB8DCF7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF3D82E6)),
          const Spacer(),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF567184))),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.white,
              color: const Color(0xFF3D82E6),
            ),
          ),
        ],
      ),
    );
  }
}
