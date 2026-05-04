import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../../services/local/database_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onOpenLearn});

  final VoidCallback? onOpenLearn;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _tips = [
    'Tip: Di Jepang, ketepatan waktu sangat penting.',
    'Tip: Siapkan dokumen visa minimal 3 bulan sebelum intake.',
    'Tip: Cari scholarship deadline sebelum memilih kampus.',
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
        _nextTip();
      }
    });
  }

  @override
  void dispose() {
    _gyroSub?.cancel();
    super.dispose();
  }

  void _nextTip() {
    setState(() {
      final next = (_tips.indexOf(_tip) + 1) % _tips.length;
      _tip = _tips[next];
    });
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE7F5FF), Color(0xFFF9FCFF)],
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0xFFD9ECFF),
                  child: Icon(Icons.person, color: Color(0xFF266291)),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'Hello, User',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0D1C2E),
                    ),
                  ),
                ),
                IconButton.filled(
                  onPressed: () => context.push('/notifications'),
                  style: IconButton.styleFrom(backgroundColor: Colors.white),
                  icon: const Icon(Icons.notifications_none_rounded,
                      color: Color(0xFF266291)),
                ),
              ],
            ),
            const SizedBox(height: 30),
            const _QuoteCard(),
            const SizedBox(height: 24),
            const _ProgressCard(),
            const SizedBox(height: 24),
            InkWell(
              onTap: () => context.push('/chat'),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 210,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF9CCDFC), Color(0xFF73B4EE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 12,
                        offset: Offset(0, 6))
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: const BoxDecoration(
                          color: Color(0x55FFFFFF), shape: BoxShape.circle),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Image.asset('assets/images/bot_badge.png',
                            fit: BoxFit.contain),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Chat with Lexie',
                        style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            color: Colors.white)),
                    const SizedBox(height: 4),
                    const Text('Your AI study abroad assistant',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xEFFFFFFF))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                const Expanded(
                    child: Text('Recommended for You',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w900))),
                TextButton(
                    onPressed: () => _showArticle(context),
                    child: const Text('View All')),
              ],
            ),
            _ArticleTile(
              image: 'assets/images/article.png',
              title: 'The Secret to Tense Consistency',
              subtitle: 'Consistency is key to mastering grammar...',
              onTap: () => _showArticle(context),
            ),
            const SizedBox(height: 14),
            _ArticleTile(
              image: 'assets/images/gamification_student.png',
              title: 'Mastering the Semicolon',
              subtitle: 'Avoid common pitfalls in punctuation...',
              onTap: () => context.go('/app'),
            ),
            const SizedBox(height: 26),
            SizedBox(
              height: 72,
              child: FilledButton.icon(
                onPressed: widget.onOpenLearn,
                icon: const Icon(Icons.playlist_add_check_rounded),
                label: const Text('Take Today\'s Quiz',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF266291),
                    foregroundColor: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _nextTip,
              child: Text(_tip,
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xFF567184))),
            ),
          ],
        ),
      ),
    );
  }

  void _showArticle(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('The Key to Success: Consistent Study Habits'),
        content: const Text(
            'A steady 20-minute grammar routine is easier to maintain than one long weekly session. Pair quiz practice with a small review note after every mistake.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(28)),
      child: const Column(
        children: [
          Icon(Icons.format_quote_rounded, color: Color(0xFF266291), size: 32),
          SizedBox(height: 8),
          Text(
            '"Grammar is the logic of speech, even as logic is the grammar of reason."',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 18,
                height: 1.35,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0D1C2E)),
          ),
          SizedBox(height: 14),
          Text('Quote from Richard Chenevix Trench',
              style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF717880),
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatefulWidget {
  const _ProgressCard();

  @override
  State<_ProgressCard> createState() => _ProgressCardState();
}

class _ProgressCardState extends State<_ProgressCard> {
  Map<String, int> _progress = const {};

  @override
  void initState() {
    super.initState();
    DatabaseHelper.instance.getQuizProgress().then((value) {
      if (mounted) setState(() => _progress = value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final mastery = (_progress['reading_score'] ?? 0).clamp(0, 100);
    final level = ((_progress['total_points'] ?? 0) ~/ 250) + 1;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD5E3FC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$mastery%',
              style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF266291))),
          const SizedBox(height: 4),
          const Text('Grammar Mastery',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF41474F))),
          const SizedBox(height: 28),
          Row(
            children: [
              const Expanded(
                  child: Text('Current Progress',
                      style: TextStyle(
                          color: Color(0xFF717880),
                          fontWeight: FontWeight.w800))),
              Text('Level $level/20',
                  style: const TextStyle(
                      color: Color(0xFF717880), fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
              value: mastery / 100,
              minHeight: 12,
              borderRadius: BorderRadius.circular(99),
              color: const Color(0xFF266291),
              backgroundColor: Colors.white),
        ],
      ),
    );
  }
}

class _ArticleTile extends StatelessWidget {
  const _ArticleTile(
      {required this.image,
      required this.title,
      required this.subtitle,
      required this.onTap});
  final String image;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(28)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child:
                  Image.asset(image, width: 82, height: 82, fit: BoxFit.cover),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0D1C2E))),
                  const SizedBox(height: 8),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF717880),
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
