import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/tools_provider.dart';
import '../../services/local/database_helper.dart';
import '../widgets/figma_primitives.dart';

class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  Map<String, int> _progress = const {};

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final progress = await DatabaseHelper.instance.getQuizProgress();
    if (mounted) setState(() => _progress = progress);
  }

  Future<void> _startQuiz() async {
    const questions = [
      _Question(
          'She _____ to campus every morning.', ['go', 'goes', 'going'], 1),
      _Question('A synonym of “assist” is...', ['help', 'avoid', 'delay'], 0),
      _Question('I have lived here _____ 2022.', ['for', 'since', 'during'], 1),
    ];
    var score = 0;

    for (final question in questions) {
      final answer = await showDialog<int>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(question.prompt),
          children: [
            for (var i = 0; i < question.options.length; i++)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, i),
                child: Text(question.options[i]),
              ),
          ],
        ),
      );
      if (answer == question.correctIndex) score++;
    }

    final percent = ((score / questions.length) * 100).round();
    await DatabaseHelper.instance
        .saveSkillScore('reading_score', percent, score * 20);
    await _loadProgress();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Grammar Quiz score: $percent%')),
    );
  }

  Future<void> _openReading() async {
    const question = _Question(
      'Passage: Scholarships often require essays, transcripts, and English scores. What is commonly required?',
      ['Sports certificate', 'English scores', 'Driving license'],
      1,
    );
    final answer = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Reading Practice'),
        children: [
          for (var i = 0; i < question.options.length; i++)
            SimpleDialogOption(
                onPressed: () => Navigator.pop(context, i),
                child: Text(question.options[i])),
        ],
      ),
    );
    final score = answer == question.correctIndex ? 100 : 40;
    await DatabaseHelper.instance.saveSkillScore(
        'reading_score', score, answer == question.correctIndex ? 30 : 5);
    await _loadProgress();
  }

  Future<void> _openListening() async {
    final answer = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Listening Practice'),
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
                'Audio transcript: The deadline for the scholarship is March 15.'),
          ),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 0),
              child: const Text('March 15')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(context, 1),
              child: const Text('May 30')),
        ],
      ),
    );
    final score = answer == 0 ? 100 : 40;
    await DatabaseHelper.instance
        .saveSkillScore('listening_score', score, answer == 0 ? 30 : 5);
    await _loadProgress();
  }

  Future<void> _openWriting() async {
    final controller = TextEditingController();
    String? feedback;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Writing AI Feedback'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  minLines: 4,
                  maxLines: 6,
                  decoration: const InputDecoration(
                      hintText: 'Write a short study abroad essay...'),
                ),
                if (feedback != null) ...[
                  const SizedBox(height: 12),
                  Text(feedback!),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close')),
            FilledButton(
              onPressed: () async {
                feedback = await ref
                    .read(aiAdvisorServiceProvider)
                    .writingFeedback(controller.text);
                await DatabaseHelper.instance
                    .saveSkillScore('writing_score', 75, 25);
                await _loadProgress();
                setDialogState(() {});
              },
              child: const Text('Get Feedback'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  Future<void> _openSpeaking() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Speaking AI Feedback'),
        content: const Text(
            'Practice prompt: Tell me why you want to study abroad. Tap finish after speaking for 30 seconds.\n\nFeedback: Good structure. Add one specific example and speak a little slower.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
          FilledButton(
            onPressed: () async {
              await DatabaseHelper.instance
                  .saveSkillScore('speaking_score', 70, 20);
              await _loadProgress();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Finish Practice'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double value(String key) => ((_progress[key] ?? 0).clamp(0, 100)) / 100;

    return FigmaGradientScaffold(
      showTopCircle: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          const AbroadPageHeader(
              title: 'Learn English',
              subtitle: 'IELTS/TOEFL practice, mini game, and AI feedback'),
          const SizedBox(height: 14),
          _QuizHero(onTap: _startQuiz),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _SkillCard(
                  title: 'Reading',
                  subtitle: 'Passage + questions',
                  icon: Icons.chrome_reader_mode_outlined,
                  progress: value('reading_score'),
                  onTap: _openReading),
              _SkillCard(
                  title: 'Listening',
                  subtitle: 'Audio practice',
                  icon: Icons.headphones_outlined,
                  progress: value('listening_score'),
                  onTap: _openListening),
              _SkillCard(
                  title: 'Writing',
                  subtitle: 'AI essay feedback',
                  icon: Icons.rate_review_outlined,
                  progress: value('writing_score'),
                  onTap: _openWriting),
              _SkillCard(
                  title: 'Speaking',
                  subtitle: 'Record + feedback',
                  icon: Icons.mic_none_rounded,
                  progress: value('speaking_score'),
                  onTap: _openSpeaking),
            ],
          ),
          const SizedBox(height: 14),
          FigmaSectionCard(
            title: 'Progress Tracking',
            subtitle:
                'Total points: ${_progress['total_points'] ?? 0} • Streak: ${_progress['streak_day'] ?? 0} day',
            trailing:
                const Icon(Icons.storage_outlined, color: Color(0xFF3D82E6)),
          ),
        ],
      ),
    );
  }
}

class _QuizHero extends StatelessWidget {
  const _QuizHero({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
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
                  Text('Grammar Quiz',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  SizedBox(height: 8),
                  Text(
                      'Play grammar, vocabulary, and synonym rounds. Score goes to SQLite.'),
                ],
              ),
            ),
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                  color: Color(0xFFD9ECFF), shape: BoxShape.circle),
              child: const Icon(Icons.quiz_outlined,
                  size: 34, color: Color(0xFF3D82E6)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.progress,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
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
            Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(subtitle,
                style: const TextStyle(fontSize: 11, color: Color(0xFF567184))),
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
      ),
    );
  }
}

class _Question {
  const _Question(this.prompt, this.options, this.correctIndex);
  final String prompt;
  final List<String> options;
  final int correctIndex;
}
