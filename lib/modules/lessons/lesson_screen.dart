import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/lesson.dart';
import '../../data/progress_repository.dart';
import '../navigation/main_navigation_shell.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.lesson});

  final Lesson lesson;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  bool _started = false;
  bool _showIncorrect = false;
  bool _answeredCorrectly = false;
  bool _madeMistake = false;
  bool _finished = false;
  bool _wasAlreadyComplete = false;
  int _index = 0;
  int _firstTryCorrect = 0;
  int _mistakes = 0;

  LessonExercise get _exercise => widget.lesson.exercises[_index];

  Future<void> _submitAnswer(String value) async {
    if (_answeredCorrectly || _showIncorrect) return;
    if (value.trim().toLowerCase() == _exercise.answer.trim().toLowerCase()) {
      setState(() {
        _answeredCorrectly = true;
        if (!_madeMistake) _firstTryCorrect++;
      });
      return;
    }
    setState(() {
      _showIncorrect = true;
      _madeMistake = true;
      _mistakes++;
    });
  }

  Future<void> _continue() async {
    if (_index < widget.lesson.exercises.length - 1) {
      setState(() {
        _index++;
        _showIncorrect = false;
        _answeredCorrectly = false;
        _madeMistake = false;
      });
      return;
    }
    final repository = Get.find<ProgressRepository>();
    final before = await repository.load();
    final alreadyComplete = before.completedLessonIds.contains(
      widget.lesson.id,
    );
    await repository.completeLesson(widget.lesson.id, xp: 30);
    if (!mounted) return;
    setState(() {
      _wasAlreadyComplete = alreadyComplete;
      _finished = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _buildResults(context);
    if (!_started) return _buildIntroduction(context);
    return _buildExercise(context);
  }

  Widget _buildIntroduction(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.lesson.unit)),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
            children: [
              Text(
                widget.lesson.level,
                style: const TextStyle(
                  color: Color(0xFF238B00),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.lesson.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: 'Today you will learn',
                icon: Icons.flag_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final objective in widget.lesson.objectives)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Color(0xFF58CC02),
                              size: 19,
                            ),
                            const SizedBox(width: 9),
                            Expanded(child: Text(objective)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _SectionCard(
                title: 'New words',
                icon: Icons.auto_stories_rounded,
                child: Column(
                  children: [
                    for (final word in widget.lesson.vocabulary)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          word.word,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          '${word.ipa} · ${word.meaning}\n${word.example}',
                        ),
                        isThreeLine: true,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _SectionCard(
                title: widget.lesson.grammarTitle,
                icon: Icons.rule_rounded,
                child: Text(widget.lesson.grammarExplanation),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () => setState(() => _started = true),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(
                  'Begin ${widget.lesson.exercises.length} activities',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _buildExercise(BuildContext context) {
    final total = widget.lesson.exercises.length;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Exit lesson',
          onPressed: () => Get.back(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text('Activity ${_index + 1} of $total'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: (_index + 1) / total,
                      minHeight: 9,
                      backgroundColor: const Color(0xFFE4EBD9),
                      color: const Color(0xFF58CC02),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                    children: [
                      _ActivityTypeLabel(type: _exercise.type),
                      if (_exercise.passage != null) ...[
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Text(_exercise.passage!),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        _exercise.prompt,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 20),
                      for (final option in _exercise.options)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: OutlinedButton(
                            onPressed: _showIncorrect || _answeredCorrectly
                                ? null
                                : () => _submitAnswer(option),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(56),
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 14,
                              ),
                              side: BorderSide(
                                color:
                                    _answeredCorrectly &&
                                        option == _exercise.answer
                                    ? const Color(0xFF58CC02)
                                    : const Color(0xFFDCE5D4),
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              option,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF263238),
                              ),
                            ),
                          ),
                        ),
                      if (_showIncorrect) ...[
                        const SizedBox(height: 4),
                        _FeedbackPanel(
                          title: 'Not quite yet',
                          color: const Color(0xFFFFF2E5),
                          explanation:
                              '${_exercise.explanation}\nCorrect answer: ${_exercise.answer}\n\nAnother example: ${_exercise.example}',
                        ),
                      ],
                      if (_answeredCorrectly) ...[
                        const SizedBox(height: 4),
                        _FeedbackPanel(
                          title: 'That’s right!',
                          color: const Color(0xFFE8F8D8),
                          explanation:
                              '${_exercise.explanation}\n\nAnother example: ${_exercise.example}',
                        ),
                      ],
                    ],
                  ),
                ),
                if (_showIncorrect || _answeredCorrectly)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _showIncorrect
                            ? () => setState(() => _showIncorrect = false)
                            : _continue,
                        child: Text(
                          _showIncorrect
                              ? 'Try again'
                              : _index == total - 1
                              ? 'Finish lesson'
                              : 'Continue',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final total = widget.lesson.exercises.length;
    final earned = _wasAlreadyComplete ? 0 : 30;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.celebration_rounded,
                    color: Color(0xFF58CC02),
                    size: 76,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Lesson complete!',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.lesson.title,
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _ResultRow(
                            'Correct on first try',
                            '$_firstTryCorrect / $total',
                          ),
                          _ResultRow('Mistakes reviewed', '$_mistakes'),
                          _ResultRow('XP earned', '+$earned XP'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _mistakes == 0
                        ? 'Excellent work. Keep your momentum going!'
                        : 'Mistakes are part of learning. Revisit the examples to strengthen these greetings.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () =>
                          Get.offAll(() => const MainNavigationShell()),
                      child: const Text('Back to learning path'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF238B00)),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}

class _ActivityTypeLabel extends StatelessWidget {
  const _ActivityTypeLabel({required this.type});

  final ExerciseType type;

  @override
  Widget build(BuildContext context) {
    final label = switch (type) {
      ExerciseType.multipleChoice => 'PICK THE BEST ANSWER',
      ExerciseType.trueFalse => 'TRUE OR FALSE',
      ExerciseType.fillBlank => 'COMPLETE THE SENTENCE',
      ExerciseType.readAndAnswer => 'READ AND ANSWER',
      ExerciseType.translation => 'TRANSLATION',
    };
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF238B00),
        fontSize: 12,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({
    required this.title,
    required this.color,
    required this.explanation,
  });

  final String title;
  final Color color;
  final String explanation;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 7),
        Text(explanation),
      ],
    ),
  );
}

class _ResultRow extends StatelessWidget {
  const _ResultRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
      ],
    ),
  );
}
