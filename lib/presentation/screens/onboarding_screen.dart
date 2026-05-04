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
    _OnboardData(
        'Discover Your Next Opportunity!',
        'Easily find scholarships, internships, and programs that match your dreams.',
        'assets/images/graduate_certificate.png'),
    _OnboardData(
        'Your Personal Study Assistant!',
        'Ask anything about scholarships, IELTS, or applications. Lexie is here to help, 24/7!',
        'assets/images/ai_robot.png'),
    _OnboardData(
        'Join the Community!',
        'Share your journey, ask questions, and connect with others chasing the same dream.',
        'assets/images/community.png'),
    _OnboardData(
        'Level Up Your English Skills!',
        'Practice grammar, prepare for tests like IELTS/TOEFL, and boost your confidence.',
        'assets/images/gamification_student.png'),
    _OnboardData(
        'Ace Your Application Journey!',
        'Get step-by-step guidance for writing CVs, motivation letters, and applying for visas.',
        'assets/images/travel_woman.png'),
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
            const SizedBox(height: 34),
            Expanded(
              flex: 6,
              child: Center(
                child:
                    Image.asset(item.asset, height: 355, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 14),
            Text(item.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 21, fontWeight: FontWeight.w800, height: 1.25)),
            const SizedBox(height: 14),
            Text(item.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14, height: 1.35, fontWeight: FontWeight.w700)),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _index ? const Color(0xFF7D9DB5) : Colors.white,
                  ),
                ),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                if (_index < _pages.length - 1)
                  TextButton(
                    onPressed: () => context.go('/register'),
                    child: const Text('Skip',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF7D9DB5))),
                  )
                else
                  const SizedBox(width: 88),
                const Spacer(),
                _index == _pages.length - 1
                    ? Expanded(
                        flex: 12,
                        child: SizedBox(
                          height: 58,
                          child: FilledButton(
                            onPressed: () => context.go('/register'),
                            child: const Text('Start Now',
                                style: TextStyle(fontSize: 18)),
                          ),
                        ),
                      )
                    : SizedBox(
                        width: 64,
                        height: 64,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: const CircleBorder()),
                          onPressed: () => setState(() => _index++),
                          child:
                              const Icon(Icons.chevron_right_rounded, size: 42),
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
  const _OnboardData(this.title, this.subtitle, this.asset);
  final String title;
  final String subtitle;
  final String asset;
}
