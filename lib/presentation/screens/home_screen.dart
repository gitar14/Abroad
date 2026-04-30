import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/figma_primitives.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FigmaGradientScaffold(
      showTopCircle: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Color(0xFF3D82E6)),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello, Kak Gem', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    SizedBox(height: 3),
                    Text('Ready for your abroad journey?', style: TextStyle(fontSize: 12, color: Color(0xFF567184))),
                  ],
                ),
              ),
              IconButton.filled(
                onPressed: () => context.push('/notifications'),
                icon: const Icon(Icons.notifications_none_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.74),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.format_quote_rounded, color: Color(0xFF3D82E6)),
                    SizedBox(width: 8),
                    Text('Daily Motivation', style: TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Success is where preparation and opportunity meet.',
                  style: TextStyle(fontSize: 18, height: 1.28, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => context.push('/chat'),
                  icon: const Icon(Icons.smart_toy_outlined),
                  label: const Text('Ask Lexie Advisor'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const AbroadPageHeader(title: 'Today Overview', subtitle: 'SQLite progress, reminder, and article'),
          const SizedBox(height: 12),
          const _ProgressPanel(),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              FeaturePill(icon: Icons.public, label: 'University API'),
              FeaturePill(icon: Icons.currency_exchange, label: 'Currency'),
              FeaturePill(icon: Icons.schedule, label: 'Timezone'),
              FeaturePill(icon: Icons.vibration, label: 'Gyro tips'),
            ],
          ),
          const SizedBox(height: 16),
          const FigmaSectionCard(
            title: 'Today Article',
            subtitle: 'How Indonesian students choose the right major, country, and scholarship timeline.',
            trailing: Icon(Icons.article_outlined, color: Color(0xFF3D82E6)),
          ),
          const FigmaSectionCard(
            title: 'Study Reminder',
            subtitle: 'Time to practice English today. Keep your learning streak active.',
            trailing: Icon(Icons.alarm_rounded, color: Color(0xFF3D82E6)),
          ),
          const FigmaSectionCard(
            title: 'Gyroscope Tip',
            subtitle: 'Rotate your phone to reveal a random study abroad culture tip.',
            trailing: Icon(Icons.screen_rotation_alt_outlined, color: Color(0xFF3D82E6)),
          ),
        ],
      ),
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel();

  @override
  Widget build(BuildContext context) {
    final skills = [
      ('Reading', 0.68),
      ('Listening', 0.54),
      ('Writing', 0.46),
      ('Speaking', 0.61),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFD9ECFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFB8DCF7)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.emoji_events_outlined, color: Color(0xFF3D82E6)),
              SizedBox(width: 8),
              Expanded(child: Text('IELTS Progress', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
              Text('820 pts', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF3D82E6))),
            ],
          ),
          const SizedBox(height: 14),
          for (final skill in skills) ...[
            Row(
              children: [
                SizedBox(width: 72, child: Text(skill.$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: skill.$2,
                      minHeight: 8,
                      backgroundColor: Colors.white,
                      color: const Color(0xFF3D82E6),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text('${(skill.$2 * 100).round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 9),
          ],
        ],
      ),
    );
  }
}
