import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../../services/local/database_helper.dart';
import '../widgets/figma_primitives.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _tips = [
    'Tip: Di Jepang, ketepatan waktu sangat penting.',
    'Tip: Siapkan dokumen visa minimal 3 bulan sebelum intake.',
    'Tip: Kampus UK sering meminta personal statement yang spesifik.',
    'Tip: Cari kota dengan transportasi publik kuat untuk menghemat biaya.',
  ];

  StreamSubscription<GyroscopeEvent>? _gyroSub;
  String _tip = _tips.first;
  DateTime _lastTipAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _gyroSub = gyroscopeEventStream().listen((event) {
      final movement = event.x.abs() + event.y.abs() + event.z.abs();
      if (movement > 5 && DateTime.now().difference(_lastTipAt).inSeconds > 2) {
        _lastTipAt = DateTime.now();
        setState(() {
          final next = (_tips.indexOf(_tip) + 1) % _tips.length;
          _tip = _tips[next];
        });
      }
    });
  }

  @override
  void dispose() {
    _gyroSub?.cancel();
    super.dispose();
  }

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
                    Text('Hello, Kak Gem',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800)),
                    SizedBox(height: 3),
                    Text('Ready for your abroad journey?',
                        style:
                            TextStyle(fontSize: 12, color: Color(0xFF567184))),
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
                    Text('Daily Motivation',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Success is where preparation and opportunity meet.',
                  style: TextStyle(
                      fontSize: 18, height: 1.28, fontWeight: FontWeight.w800),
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
          const AbroadPageHeader(
              title: 'Today Overview',
              subtitle: 'SQLite progress, reminder, and article'),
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
            subtitle:
                'How Indonesian students choose the right major, country, and scholarship timeline.',
            trailing: Icon(Icons.article_outlined, color: Color(0xFF3D82E6)),
          ),
          const FigmaSectionCard(
            title: 'Study Reminder',
            subtitle:
                'Time to practice English today. Keep your learning streak active.',
            trailing: Icon(Icons.alarm_rounded, color: Color(0xFF3D82E6)),
          ),
          const FigmaSectionCard(
            title: 'Gyroscope Tip',
            subtitle:
                'Rotate your phone to reveal a random study abroad culture tip.',
            trailing: Icon(Icons.screen_rotation_alt_outlined,
                color: Color(0xFF3D82E6)),
          ),
          FigmaSectionCard(
            title: 'Current Tip',
            subtitle: _tip,
            trailing:
                const Icon(Icons.lightbulb_outline, color: Color(0xFF3D82E6)),
          ),
        ],
      ),
    );
  }
}

class _ProgressPanel extends StatefulWidget {
  const _ProgressPanel();

  @override
  State<_ProgressPanel> createState() => _ProgressPanelState();
}

class _ProgressPanelState extends State<_ProgressPanel> {
  Map<String, int>? _progress;

  @override
  void initState() {
    super.initState();
    DatabaseHelper.instance.getQuizProgress().then((value) {
      if (mounted) setState(() => _progress = value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress ??
        {
          'reading_score': 0,
          'listening_score': 0,
          'writing_score': 0,
          'speaking_score': 0,
          'total_points': 0,
          'streak_day': 0,
        };
    final skills = [
      ('Reading', (progress['reading_score'] ?? 0) / 100),
      ('Listening', (progress['listening_score'] ?? 0) / 100),
      ('Writing', (progress['writing_score'] ?? 0) / 100),
      ('Speaking', (progress['speaking_score'] ?? 0) / 100),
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
          Row(
            children: [
              const Icon(Icons.emoji_events_outlined, color: Color(0xFF3D82E6)),
              const SizedBox(width: 8),
              const Expanded(
                  child: Text('IELTS Progress',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800))),
              Text('${progress['total_points'] ?? 0} pts',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: Color(0xFF3D82E6))),
            ],
          ),
          const SizedBox(height: 14),
          for (final skill in skills) ...[
            Row(
              children: [
                SizedBox(
                    width: 72,
                    child: Text(skill.$1,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700))),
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
                Text('${(skill.$2 * 100).round()}%',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 9),
          ],
        ],
      ),
    );
  }
}
