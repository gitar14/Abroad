import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/grammar_question.dart';
import '../../providers/tools_provider.dart';
import '../../services/local/database_helper.dart';
import '../widgets/figma_primitives.dart';

enum _QuizMode { landing, question, result, game }

class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  _QuizMode _mode = _QuizMode.landing;
  List<GrammarQuestion> _questions = const [];
  final List<int> _answers = [];
  Map<String, int> _progress = const {};
  int _index = 0;
  int? _selected;
  bool _isLoading = false;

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
    setState(() => _isLoading = true);
    final questions =
        await ref.read(grammarQuizServiceProvider).fetchQuestions(limit: 10);
    if (!mounted) return;
    setState(() {
      _questions = questions;
      _answers.clear();
      _index = 0;
      _selected = null;
      _mode = _QuizMode.question;
      _isLoading = false;
    });
  }

  Future<void> _finishQuiz() async {
    final score = _score;
    final percent = ((score / _questions.length) * 100).round();
    await DatabaseHelper.instance
        .saveSkillScore('reading_score', percent, score * 15);
    await _loadProgress();
    if (!mounted) return;
    setState(() => _mode = _QuizMode.result);
  }

  int get _score {
    var score = 0;
    for (var i = 0; i < _answers.length && i < _questions.length; i++) {
      if (_answers[i] == _questions[i].correctIndex) score++;
    }
    return score;
  }

  int get _level => ((_progress['total_points'] ?? 0) ~/ 250) + 1;

  @override
  Widget build(BuildContext context) {
    return FigmaGradientScaffold(
      showTopCircle: false,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: switch (_mode) {
          _QuizMode.landing => _QuizLanding(
              progress: _progress,
              level: _level,
              isLoading: _isLoading,
              onStart: _startQuiz,
              onGameStart: () => setState(() => _mode = _QuizMode.game),
            ),
          _QuizMode.question => _QuizQuestion(
              question: _questions[_index],
              index: _index,
              total: _questions.length,
              selected: _selected,
              onSelect: (value) => setState(() => _selected = value),
              onNext: () {
                if (_selected == null) return;
                _answers.add(_selected!);
                if (_index == _questions.length - 1) {
                  _finishQuiz();
                } else {
                  setState(() {
                    _index++;
                    _selected = null;
                  });
                }
              },
            ),
          _QuizMode.result => _QuizResult(
              score: _score,
              total: _questions.length,
              questions: _questions,
              answers: _answers,
              onPlayAgain: _startQuiz,
              onMainMenu: () => setState(() => _mode = _QuizMode.landing),
            ),
          _QuizMode.game => _VocabHuntGame(
              onExit: () => setState(() => _mode = _QuizMode.landing),
            ),
        },
      ),
    );
  }
}

class _QuizLanding extends StatelessWidget {
  const _QuizLanding({
    required this.progress,
    required this.level,
    required this.isLoading,
    required this.onStart,
    required this.onGameStart,
  });

  final Map<String, int> progress;
  final int level;
  final bool isLoading;
  final VoidCallback onStart;
  final VoidCallback onGameStart;

  @override
  Widget build(BuildContext context) {
    final points = progress['total_points'] ?? 0;
    final streak = progress['streak_day'] ?? 0;
    final levelProgress = (points % 250) / 250;

    return ListView(
      key: const ValueKey('landing'),
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
      children: [
        const AbroadPageHeader(
            title: 'abroad', subtitle: 'Adaptive English mastery quiz'),
        const SizedBox(height: 18),
        ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Image.asset('assets/images/gamification_student.png',
              height: 260, fit: BoxFit.contain),
        ),
        const SizedBox(height: 18),
        const Text('English Mastery Quiz',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 30, fontWeight: FontWeight.w900, height: 1.1)),
        const SizedBox(height: 12),
        const Text(
            'Sharpen grammar for IELTS, TOEFL, scholarship essays, and interviews with short focused rounds.',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 16, height: 1.45, color: Color(0xFF41474F))),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
                child: _MetricCard(
                    icon: Icons.bolt,
                    value: '$points XP',
                    label: 'Total Points')),
            const SizedBox(width: 12),
            Expanded(
                child: _MetricCard(
                    icon: Icons.local_fire_department_outlined,
                    value: '$streak Day',
                    label: 'Streak')),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: const Color(0xFFDCE9FF),
              borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Level $level',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF266291))),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                  value: levelProgress,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(99)),
              const SizedBox(height: 8),
              const Text('Answer questions correctly to unlock the next level.',
                  style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 62,
          child: FilledButton(
            onPressed: isLoading ? null : onStart,
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF266291),
                foregroundColor: Colors.white),
            child: Text(
                isLoading ? 'Preparing your quiz...' : 'Start Grammar Quiz',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 58,
          child: FilledButton.tonalIcon(
            onPressed: onGameStart,
            icon: const Icon(Icons.grid_view_rounded),
            label: const Text('Play Vocab Hunt',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    );
  }
}

class _QuizQuestion extends StatelessWidget {
  const _QuizQuestion({
    required this.question,
    required this.index,
    required this.total,
    required this.selected,
    required this.onSelect,
    required this.onNext,
  });

  final GrammarQuestion question;
  final int index;
  final int total;
  final int? selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final answered = selected != null;
    final correct = selected == question.correctIndex;
    return ListView(
      key: const ValueKey('question'),
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
      children: [
        const AbroadPageHeader(
            title: 'abroad', subtitle: 'Choose the best answer'),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
                child: Text('Question ${index + 1} of $total',
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF266291)))),
            Chip(
                avatar: const Icon(Icons.timer_outlined, size: 18),
                label: Text('${15 - index}:00')),
          ],
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
            value: (index + 1) / total,
            minHeight: 10,
            borderRadius: BorderRadius.circular(99)),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x11000000),
                    blurRadius: 18,
                    offset: Offset(0, 8))
              ]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(spacing: 8, children: [
                _Tag(question.topic, const Color(0xFFFFDF9F)),
                _Tag(question.level, const Color(0xFFCEE5FF))
              ]),
              const SizedBox(height: 22),
              Text(question.prompt,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w900, height: 1.25)),
            ],
          ),
        ),
        const SizedBox(height: 26),
        for (var i = 0; i < question.options.length; i++)
          _AnswerOption(
            letter: String.fromCharCode(65 + i),
            text: question.options[i],
            selected: selected == i,
            correct: answered && i == question.correctIndex,
            wrong:
                answered && selected == i && selected != question.correctIndex,
            onTap: () => onSelect(i),
          ),
        const SizedBox(height: 20),
        SizedBox(
          height: 58,
          child: FilledButton(
            onPressed: answered ? onNext : null,
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF6063EE),
                foregroundColor: Colors.white),
            child: Text(
                index == total - 1
                    ? 'See Result'
                    : answered
                        ? 'Next Question'
                        : 'Choose an Answer',
                style: const TextStyle(fontSize: 18)),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: const Color(0xFFDCE9FF),
              borderRadius: BorderRadius.circular(18)),
          child: Text(
            answered
                ? (correct
                    ? 'Correct. ${question.explanation}'
                    : 'Not quite. ${question.explanation}')
                : 'Tip: ${question.tip}',
            style: const TextStyle(fontSize: 14, height: 1.45),
          ),
        ),
      ],
    );
  }
}

class _QuizResult extends StatelessWidget {
  const _QuizResult({
    required this.score,
    required this.total,
    required this.questions,
    required this.answers,
    required this.onPlayAgain,
    required this.onMainMenu,
  });

  final int score;
  final int total;
  final List<GrammarQuestion> questions;
  final List<int> answers;
  final VoidCallback onPlayAgain;
  final VoidCallback onMainMenu;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey('result'),
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
      children: [
        const AbroadPageHeader(title: 'abroad', subtitle: 'Your quiz result'),
        const SizedBox(height: 30),
        Center(
          child: Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE6EEFF), width: 10)),
            child: Center(
                child: Text('$score/$total\nSCORE',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF266291)))),
          ),
        ),
        const SizedBox(height: 24),
        Text(score >= (total * .7) ? 'Great job!' : 'Good start!',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Review your answers and play again to grow your XP.',
            textAlign: TextAlign.center),
        const SizedBox(height: 28),
        const Text('Question Review',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        for (var i = 0; i < questions.length; i++)
          _ReviewCard(
              question: questions[i],
              selected: i < answers.length ? answers[i] : -1),
        const SizedBox(height: 20),
        FilledButton.icon(
            onPressed: onPlayAgain,
            icon: const Icon(Icons.refresh),
            label: const Text('Play Again'),
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF266291),
                foregroundColor: Colors.white)),
        const SizedBox(height: 10),
        FilledButton.tonalIcon(
            onPressed: onMainMenu,
            icon: const Icon(Icons.home_outlined),
            label: const Text('Main Menu')),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(
      {required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: Color(0x0F000000), blurRadius: 12)
          ]),
      child: Column(children: [
        Icon(icon, color: const Color(0xFF266291)),
        const SizedBox(height: 8),
        Text(value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        Text(label)
      ]),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, this.color);
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Chip(
      label: Text(label),
      backgroundColor: color,
      visualDensity: VisualDensity.compact);
}

class _AnswerOption extends StatelessWidget {
  const _AnswerOption(
      {required this.letter,
      required this.text,
      required this.selected,
      required this.correct,
      required this.wrong,
      required this.onTap});
  final String letter;
  final String text;
  final bool selected;
  final bool correct;
  final bool wrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFF266291) : Colors.white;
    final fg = selected ? Colors.white : const Color(0xFF0D1C2E);
    final border = correct
        ? Colors.green
        : wrong
            ? Colors.red
            : const Color(0xFFC1C7D0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: border),
              boxShadow: selected
                  ? const [
                      BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 12,
                          offset: Offset(0, 6))
                    ]
                  : null),
          child: Row(children: [
            CircleAvatar(
                backgroundColor:
                    selected ? Colors.white24 : const Color(0xFFEFF4FF),
                child: Text(letter,
                    style: TextStyle(color: fg, fontWeight: FontWeight.w800))),
            const SizedBox(width: 16),
            Expanded(
                child: Text(text,
                    style: TextStyle(
                        color: fg, fontSize: 17, fontWeight: FontWeight.w700))),
            Icon(
                correct
                    ? Icons.check_circle
                    : wrong
                        ? Icons.cancel
                        : Icons.radio_button_unchecked,
                color: correct
                    ? Colors.green
                    : wrong
                        ? Colors.red
                        : const Color(0xFFB4BCC8)),
          ]),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.question, required this.selected});
  final GrammarQuestion question;
  final int selected;

  @override
  Widget build(BuildContext context) {
    final correct = selected == question.correctIndex;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border(
              left: BorderSide(
                  color: correct ? Colors.green : Colors.red, width: 4))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Tag(question.topic, const Color(0xFFCEE5FF)),
        const SizedBox(height: 8),
        Text(question.prompt),
        const SizedBox(height: 8),
        Text(
            '${correct ? 'Correct' : 'Correct answer'}: ${question.options[question.correctIndex]}',
            style: const TextStyle(
                fontWeight: FontWeight.w800, color: Color(0xFF266291))),
        if (!correct && selected >= 0)
          Text('Your answer: ${question.options[selected]}',
              style: const TextStyle(color: Colors.red)),
        const SizedBox(height: 8),
        Text(question.explanation, style: const TextStyle(fontSize: 12)),
      ]),
    );
  }
}

class _VocabWord {
  const _VocabWord({required this.word, required this.clue});

  final String word;
  final String clue;
}

class _GridPoint {
  const _GridPoint(this.row, this.col);

  final int row;
  final int col;
}

const _vocabWords = [
  _VocabWord(word: 'VISA', clue: 'Official permission to study in a country.'),
  _VocabWord(word: 'IELTS', clue: 'English test often needed for admission.'),
  _VocabWord(word: 'CAMPUS', clue: 'The university area where students study.'),
  _VocabWord(
      word: 'ESSAY', clue: 'Written statement for admission or scholarship.'),
  _VocabWord(
      word: 'GRANT', clue: 'Funding that usually does not need repayment.'),
  _VocabWord(word: 'DORM', clue: 'Student housing on or near campus.'),
  _VocabWord(word: 'MAJOR', clue: 'Your chosen field of study.'),
  _VocabWord(
      word: 'FLIGHT',
      clue: 'The trip that takes you to your destination country.'),
  _VocabWord(word: 'TUITION', clue: 'The fee paid for teaching at university.'),
  _VocabWord(word: 'DEADLINE', clue: 'The last date to submit an application.'),
  _VocabWord(word: 'TRANSCRIPT', clue: 'Official record of your grades.'),
  _VocabWord(
      word: 'ALLOWANCE', clue: 'Money given regularly for living costs.'),
];

const _vocabGrid = [
  ['V', 'I', 'S', 'A', 'Q', 'B', 'Y', 'K', 'Z', 'P'],
  ['I', 'E', 'L', 'T', 'S', 'H', 'D', 'O', 'R', 'M'],
  ['E', 'S', 'S', 'A', 'Y', 'N', 'Q', 'B', 'L', 'R'],
  ['M', 'A', 'J', 'O', 'R', 'G', 'R', 'A', 'N', 'T'],
  ['C', 'A', 'M', 'P', 'U', 'S', 'V', 'Q', 'E', 'L'],
  ['F', 'L', 'I', 'G', 'H', 'T', 'K', 'O', 'P', 'A'],
  ['T', 'U', 'I', 'T', 'I', 'O', 'N', 'X', 'S', 'W'],
  ['D', 'E', 'A', 'D', 'L', 'I', 'N', 'E', 'R', 'C'],
  ['A', 'L', 'L', 'O', 'W', 'A', 'N', 'C', 'E', 'F'],
  ['T', 'R', 'A', 'N', 'S', 'C', 'R', 'I', 'P', 'T'],
];

const _wordPaths = {
  'VISA': [
    _GridPoint(0, 0),
    _GridPoint(0, 1),
    _GridPoint(0, 2),
    _GridPoint(0, 3),
  ],
  'DORM': [
    _GridPoint(1, 6),
    _GridPoint(1, 7),
    _GridPoint(1, 8),
    _GridPoint(1, 9),
  ],
  'ESSAY': [
    _GridPoint(2, 0),
    _GridPoint(2, 1),
    _GridPoint(2, 2),
    _GridPoint(2, 3),
    _GridPoint(2, 4),
  ],
  'GRANT': [
    _GridPoint(3, 5),
    _GridPoint(3, 6),
    _GridPoint(3, 7),
    _GridPoint(3, 8),
    _GridPoint(3, 9),
  ],
  'CAMPUS': [
    _GridPoint(4, 0),
    _GridPoint(4, 1),
    _GridPoint(4, 2),
    _GridPoint(4, 3),
    _GridPoint(4, 4),
    _GridPoint(4, 5),
  ],
  'IELTS': [
    _GridPoint(1, 0),
    _GridPoint(1, 1),
    _GridPoint(1, 2),
    _GridPoint(1, 3),
    _GridPoint(1, 4),
  ],
  'MAJOR': [
    _GridPoint(3, 0),
    _GridPoint(3, 1),
    _GridPoint(3, 2),
    _GridPoint(3, 3),
    _GridPoint(3, 4),
  ],
  'FLIGHT': [
    _GridPoint(5, 0),
    _GridPoint(5, 1),
    _GridPoint(5, 2),
    _GridPoint(5, 3),
    _GridPoint(5, 4),
    _GridPoint(5, 5),
  ],
  'TUITION': [
    _GridPoint(6, 0),
    _GridPoint(6, 1),
    _GridPoint(6, 2),
    _GridPoint(6, 3),
    _GridPoint(6, 4),
    _GridPoint(6, 5),
    _GridPoint(6, 6),
  ],
  'DEADLINE': [
    _GridPoint(7, 0),
    _GridPoint(7, 1),
    _GridPoint(7, 2),
    _GridPoint(7, 3),
    _GridPoint(7, 4),
    _GridPoint(7, 5),
    _GridPoint(7, 6),
    _GridPoint(7, 7),
  ],
  'TRANSCRIPT': [
    _GridPoint(9, 0),
    _GridPoint(9, 1),
    _GridPoint(9, 2),
    _GridPoint(9, 3),
    _GridPoint(9, 4),
    _GridPoint(9, 5),
    _GridPoint(9, 6),
    _GridPoint(9, 7),
    _GridPoint(9, 8),
    _GridPoint(9, 9),
  ],
  'ALLOWANCE': [
    _GridPoint(8, 0),
    _GridPoint(8, 1),
    _GridPoint(8, 2),
    _GridPoint(8, 3),
    _GridPoint(8, 4),
    _GridPoint(8, 5),
    _GridPoint(8, 6),
    _GridPoint(8, 7),
    _GridPoint(8, 8),
  ],
};

class _VocabHuntGame extends StatefulWidget {
  const _VocabHuntGame({required this.onExit});

  final VoidCallback onExit;

  @override
  State<_VocabHuntGame> createState() => _VocabHuntGameState();
}

class _VocabHuntGameState extends State<_VocabHuntGame> {
  final Set<String> _foundWords = {};
  final List<_GridPoint> _selectedPath = [];
  int _wordIndex = 0;
  int _score = 0;
  int _combo = 0;
  int _mistakes = 0;
  String _feedback = 'Tap the letters in order to spell the target word.';

  _VocabWord get _target => _vocabWords[_wordIndex];
  bool get _finished => _foundWords.length == _vocabWords.length;

  void _tapCell(int row, int col) {
    if (_finished) return;
    final path = _wordPaths[_target.word] ?? const [];
    final nextIndex = _selectedPath.length;
    if (nextIndex >= path.length) return;

    final expected = path[nextIndex];
    if (expected.row == row && expected.col == col) {
      setState(() {
        _selectedPath.add(_GridPoint(row, col));
        _feedback = _selectedPath.length == path.length
            ? 'Nice find. ${_target.word} means: ${_target.clue}'
            : 'Good. Keep following the word.';

        if (_selectedPath.length == path.length) {
          _foundWords.add(_target.word);
          _score += 120 + (_combo * 20);
          _combo += 1;
        }
      });
      return;
    }

    setState(() {
      _mistakes += 1;
      _combo = 0;
      _selectedPath.clear();
      _feedback =
          'Not that path. Start again from the first letter of ${_target.word}.';
    });
  }

  void _restart() {
    setState(() {
      _foundWords.clear();
      _selectedPath.clear();
      _wordIndex = 0;
      _score = 0;
      _combo = 0;
      _mistakes = 0;
      _feedback = 'Tap the letters in order to spell the target word.';
    });
  }

  void _nextWord() {
    if (_finished) return;
    final next =
        _vocabWords.indexWhere((item) => !_foundWords.contains(item.word));
    setState(() {
      _wordIndex = next == -1 ? _wordIndex : next;
      _selectedPath.clear();
      _feedback = 'Find ${_vocabWords[_wordIndex].word} in the grid.';
    });
  }

  bool _isSelected(int row, int col) {
    return _selectedPath.any((point) => point.row == row && point.col == col);
  }

  bool _isFoundCell(int row, int col) {
    for (final word in _foundWords) {
      final path = _wordPaths[word] ?? const [];
      if (path.any((point) => point.row == row && point.col == col)) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return _finished ? _buildResult() : _buildGame();
  }

  Widget _buildGame() {
    return ListView(
      key: const ValueKey('vocab-hunt'),
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
      children: [
        AbroadPageHeader(
          title: 'Vocab Hunt',
          subtitle: 'Find study-abroad words',
          trailing: IconButton(
            onPressed: widget.onExit,
            icon: const Icon(Icons.close_rounded),
            tooltip: 'Close game',
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _GameStat(
                label: 'Score',
                value: '$_score',
                icon: Icons.star_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _GameStat(
                label: 'Combo',
                value: 'x$_combo',
                icon: Icons.bolt_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LinearProgressIndicator(
          value: _foundWords.length / _vocabWords.length,
          minHeight: 10,
          borderRadius: BorderRadius.circular(99),
          backgroundColor: const Color(0xFFE3ECF7),
          color: const Color(0xFF2D76A9),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFFDCEEFF),
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 18,
                offset: Offset(0, 8),
              )
            ],
          ),
          child: Column(
            children: [
              const Icon(Icons.travel_explore_rounded,
                  size: 42, color: Color(0xFF266291)),
              const SizedBox(height: 12),
              Text(
                'Find: ${_target.word}',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              Text(
                _target.clue,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: Color(0xFF3F4A57),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _LetterGrid(
          grid: _vocabGrid,
          isSelected: _isSelected,
          isFound: _isFoundCell,
          onTap: _tapCell,
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in _vocabWords)
              _FoundWordChip(
                word: item.word,
                found: _foundWords.contains(item.word),
                active: item.word == _target.word,
              ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          key: ValueKey(_feedback),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF4FF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFC9E2FF)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lightbulb_outline_rounded,
                  color: Color(0xFF266291)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(_feedback,
                    style: const TextStyle(fontSize: 14, height: 1.4)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 58,
          child: FilledButton.icon(
            onPressed: _foundWords.contains(_target.word) ? _nextWord : null,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(
              _foundWords.contains(_target.word)
                  ? 'Next Word'
                  : 'Find the Word',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF266291),
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    final cleanRun = _mistakes == 0;

    return ListView(
      key: const ValueKey('vocab-result'),
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
      children: [
        const AbroadPageHeader(
          title: 'Vocab Hunt',
          subtitle: 'All words found',
        ),
        const SizedBox(height: 26),
        Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 20,
                offset: Offset(0, 10),
              )
            ],
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: const Color(0xFFDCEEFF),
                child: Icon(
                  cleanRun
                      ? Icons.emoji_events_rounded
                      : Icons.menu_book_rounded,
                  size: 46,
                  color: const Color(0xFF266291),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                cleanRun ? 'Perfect Word Hunt!' : 'Vocabulary Unlocked!',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              const Text(
                'You found useful study-abroad words for documents, campus life, funding, and travel.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, height: 1.4),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _GameStat(
                      label: 'Final Score',
                      value: '$_score',
                      icon: Icons.star_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GameStat(
                      label: 'Mistakes',
                      value: '$_mistakes',
                      icon: Icons.refresh_rounded,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: _restart,
          icon: const Icon(Icons.replay_rounded),
          label: const Text('Play Again'),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF266291),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(56),
          ),
        ),
        const SizedBox(height: 10),
        FilledButton.tonalIcon(
          onPressed: widget.onExit,
          icon: const Icon(Icons.menu_book_rounded),
          label: const Text('Back to Learn'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
          ),
        ),
      ],
    );
  }
}

class _GameStat extends StatelessWidget {
  const _GameStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 12)],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFE9F4FF),
            child: Icon(icon, size: 19, color: const Color(0xFF266291)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF66717D))),
                Text(value,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LetterGrid extends StatelessWidget {
  const _LetterGrid({
    required this.grid,
    required this.isSelected,
    required this.isFound,
    required this.onTap,
  });

  final List<List<String>> grid;
  final bool Function(int row, int col) isSelected;
  final bool Function(int row, int col) isFound;
  final void Function(int row, int col) onTap;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 16,
              offset: Offset(0, 8),
            )
          ],
        ),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: grid.length * grid.first.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: grid.first.length,
            mainAxisSpacing: 7,
            crossAxisSpacing: 7,
          ),
          itemBuilder: (context, index) {
            final row = index ~/ grid.first.length;
            final col = index % grid.first.length;
            final selected = isSelected(row, col);
            final found = isFound(row, col);
            final color = selected
                ? const Color(0xFF266291)
                : found
                    ? const Color(0xFFBFE4FF)
                    : const Color(0xFFEAF4FF);
            final textColor = selected ? Colors.white : const Color(0xFF0D1C2E);

            return InkWell(
              onTap: () => onTap(row, col),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected
                        ? const Color(0xFF1D567F)
                        : const Color(0xFFD2E6F8),
                  ),
                ),
                child: Center(
                  child: Text(
                    grid[row][col],
                    style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FoundWordChip extends StatelessWidget {
  const _FoundWordChip({
    required this.word,
    required this.found,
    required this.active,
  });

  final String word;
  final bool found;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final bg = found
        ? const Color(0xFFE8F7EF)
        : active
            ? const Color(0xFFDCEEFF)
            : Colors.white;
    final fg = found
        ? const Color(0xFF207A4B)
        : active
            ? const Color(0xFF266291)
            : const Color(0xFF5F6D7A);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: active ? const Color(0xFF8FC7F5) : const Color(0xFFE1E8F0),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            found ? Icons.check_circle_rounded : Icons.search_rounded,
            size: 15,
            color: fg,
          ),
          const SizedBox(width: 6),
          Text(
            word,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
