import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/curriculum/a1_greetings.dart';
import '../../data/models/lesson.dart';
import '../../data/progress_repository.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Practice')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Practice your English',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Short activities use questions from your available A1 lesson.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            _PracticeCard(
              icon: Icons.shuffle_rounded,
              title: 'Quick review',
              description: 'Five mixed questions · vocabulary and grammar',
              color: const Color(0xFFE9F8D8),
              onTap: () => _open(context, _quickReview(), 'quick-review'),
            ),
            _PracticeCard(
              icon: Icons.translate_rounded,
              title: 'Translation practice',
              description: 'Review a translation question from this lesson',
              color: const Color(0xFFE9F5FF),
              onTap: () => _open(
                context,
                a1GreetingsLesson.exercises
                    .where(
                      (exercise) => exercise.type == ExerciseType.translation,
                    )
                    .toList(),
                'translation',
              ),
            ),
            _PracticeCard(
              icon: Icons.menu_book_rounded,
              title: 'Reading comprehension',
              description: 'Read a short conversation and answer a question',
              color: const Color(0xFFFFF5D9),
              onTap: () => _open(
                context,
                a1GreetingsLesson.exercises
                    .where(
                      (exercise) => exercise.type == ExerciseType.readAndAnswer,
                    )
                    .toList(),
                'reading',
              ),
            ),
            const SizedBox(height: 8),
            const Card(
              child: ListTile(
                leading: Icon(Icons.info_outline_rounded),
                title: Text('More practice types are being built'),
                subtitle: Text(
                  'Speaking, listening and writing need reliable device or audio support and are not presented as available yet.',
                ),
                isThreeLine: true,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  static List<LessonExercise> _quickReview() {
    final questions = a1GreetingsLesson.exercises.toList()..shuffle(Random());
    return questions.take(min(5, questions.length)).toList();
  }

  static void _open(
    BuildContext context,
    List<LessonExercise> questions,
    String activity,
  ) {
    if (questions.isEmpty) return;
    Get.to(() => PracticeQuizScreen(questions: questions, activity: activity));
  }
}

class _PracticeCard extends StatelessWidget {
  const _PracticeCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SizedBox(
                width: 54,
                height: 54,
                child: Icon(icon, color: const Color(0xFF263238)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    ),
  );
}

class PracticeQuizScreen extends StatefulWidget {
  const PracticeQuizScreen({
    super.key,
    required this.questions,
    required this.activity,
  });

  final List<LessonExercise> questions;
  final String activity;

  @override
  State<PracticeQuizScreen> createState() => _PracticeQuizScreenState();
}

class _PracticeQuizScreenState extends State<PracticeQuizScreen> {
  int _index = 0;
  int _correct = 0;
  String? _selected;
  bool _answered = false;
  bool _saving = false;
  final Set<String> _incorrectQuestionIds = <String>{};
  late final String _sessionId = DateTime.now().microsecondsSinceEpoch
      .toString();

  LessonExercise get _question => widget.questions[_index];

  @override
  Widget build(BuildContext context) {
    final isFinished = _index >= widget.questions.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isFinished
              ? 'Practice results'
              : 'Question ${_index + 1} of ${widget.questions.length}',
        ),
      ),
      body: isFinished ? _results(context) : _questionView(context),
    );
  }

  Widget _questionView(BuildContext context) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: LinearProgressIndicator(
                value: (_index + 1) / widget.questions.length,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_question.passage case final passage?) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(passage),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    _question.prompt,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 18),
                  for (final option in _question.options)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: OutlinedButton(
                        onPressed: _answered ? null : () => _answer(option),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        child: Text(option),
                      ),
                    ),
                  if (_answered)
                    Card(
                      color: _selected == _question.answer
                          ? const Color(0xFFE9F8D8)
                          : const Color(0xFFFFF2E5),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          '${_selected == _question.answer ? 'Correct.' : 'Review this answer.'} ${_question.explanation}\nAnswer: ${_question.answer}',
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (_answered)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _next,
                    child: Text(
                      _saving
                          ? 'Saving...'
                          : _index + 1 == widget.questions.length
                          ? 'See results'
                          : 'Continue',
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  void _answer(String option) {
    setState(() {
      _selected = option;
      _answered = true;
      if (option == _question.answer) {
        _correct++;
      } else {
        _incorrectQuestionIds.add(_question.prompt);
      }
    });
  }

  Future<void> _next() async {
    if (_index + 1 == widget.questions.length) {
      setState(() => _saving = true);
      await Get.find<ProgressRepository>().recordPractice(
        PracticeRecord(
          id: _sessionId,
          activity: widget.activity,
          correctAnswers: _correct,
          questionCount: widget.questions.length,
          completedAt: DateTime.now(),
        ),
        incorrectQuestionIds: _incorrectQuestionIds,
      );
      if (!mounted) return;
    }
    setState(() {
      _index++;
      _selected = null;
      _answered = false;
      _saving = false;
    });
  }

  Widget _results(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 72,
            color: Color(0xFF238B00),
          ),
          const SizedBox(height: 14),
          Text(
            'Practice complete',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text('$_correct of ${widget.questions.length} correct'),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: Get.back,
            child: const Text('Back to practice'),
          ),
        ],
      ),
    ),
  );
}
