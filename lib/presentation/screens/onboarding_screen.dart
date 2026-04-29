import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/figma_primitives.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    _OnboardData('Discover Your Next Opportunity!', 'Easily find scholarships, internships, and programs that match your dreams.', Icons.school_outlined),
    _OnboardData('Level Up Your English Skills!', 'Practice grammar, prepare for IELTS/TOEFL, and boost your confidence.', Icons.auto_stories_outlined),
    _OnboardData('Join the Community!', 'Share your journey and connect with others chasing the same dream.', Icons.groups_2_outlined),
  ];

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final item = _pages[_index];
    return FigmaGradientScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 60),
            Container(
              width: 320,
              height: 360,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(28),
              ),
              alignment: Alignment.center,
              child: Icon(item.icon, size: 130, color: const Color(0xFF0E79C9)),
            ),
            const SizedBox(height: 36),
            Text(item.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.25)),
            const SizedBox(height: 14),
            Text(item.subtitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, height: 1.4)),
            const Spacer(),
            Row(
              children: [
                TextButton(onPressed: () => context.go('/login'), child: const Text('Skip')),
                const Spacer(),
                Row(
                  children: List.generate(
                    3,
                    (i) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _index ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: i == _index ? const Color(0xFF0E79C9) : const Color(0xFFD7E8F6),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 64,
                  height: 64,
                  child: FilledButton(
                    style: FilledButton.styleFrom(padding: EdgeInsets.zero, shape: const CircleBorder()),
                    onPressed: () {
                      if (_index < 2) {
                        setState(() => _index++);
                        return;
                      }
                      context.go('/login');
                    },
                    child: const Icon(Icons.arrow_forward_rounded),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 42),
          ],
        ),
      ),
    );
  }
}

class _OnboardData {
  const _OnboardData(this.title, this.subtitle, this.icon);
  final String title;
  final String subtitle;
  final IconData icon;
}

