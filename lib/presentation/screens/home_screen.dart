import 'package:flutter/material.dart';
import '../widgets/figma_primitives.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('Hello, Kak Gem', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.3)),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('Let\'s make your study abroad plan happen.', style: TextStyle(fontSize: 13)),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.list(
              children: const [
                FigmaSectionCard(title: 'Daily Quote', subtitle: 'Success is where preparation and opportunity meet.'),
                FigmaSectionCard(title: 'Learning Progress', subtitle: 'IELTS Reading 68% • Quiz Streak 4 days'),
                FigmaSectionCard(title: 'AI Advisor', subtitle: 'Ask Lexie about scholarships, visas, and campus life.'),
                FigmaSectionCard(title: 'Today\'s Article', subtitle: 'How Indonesian students choose the right major abroad.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

