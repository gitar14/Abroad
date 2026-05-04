class GrammarQuestion {
  const GrammarQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.topic,
    required this.level,
    required this.explanation,
    required this.tip,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String topic;
  final String level;
  final String explanation;
  final String tip;

  factory GrammarQuestion.fromJson(Map<String, dynamic> json) {
    final options = (json['options'] as List? ?? const [])
        .map((item) => item.toString())
        .where((item) => item.trim().isNotEmpty)
        .toList();
    return GrammarQuestion(
      prompt: json['prompt']?.toString() ?? '',
      options:
          options.length >= 4 ? options.take(4).toList() : _fallbackOptions,
      correctIndex: ((json['correctIndex'] as num?)?.toInt() ?? 0).clamp(0, 3),
      topic: json['topic']?.toString() ?? 'Grammar',
      level: json['level']?.toString() ?? 'Intermediate',
      explanation: json['explanation']?.toString() ??
          'Review the grammar rule and choose the form that fits the sentence.',
      tip: json['tip']?.toString() ??
          'Look for time markers and subject-verb agreement before answering.',
    );
  }

  static const _fallbackOptions = ['go', 'goes', 'went', 'gone'];
}
