import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/curriculum/a1_greetings.dart';
import '../../data/progress_repository.dart';
import '../lessons/lesson_screen.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = Get.find<ProgressRepository>();
    return Scaffold(
      appBar: AppBar(title: const Text('Learn English')),
      body: FutureBuilder<AppProgress>(
        future: repository.load(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final progress = snapshot.data ?? const AppProgress();
          final completed = progress.completedLessonIds.contains(
            a1GreetingsLesson.id,
          );
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'Your learning path',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${progress.level} · ${_levelName(progress.level)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  Card(
                    color: const Color(0xFFE9F8D8),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'UNIT 1 · FIRST CONVERSATIONS',
                            style: TextStyle(
                              color: Color(0xFF238B00),
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.7,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            a1GreetingsLesson.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${a1GreetingsLesson.objectives.length} learning goals · ${a1GreetingsLesson.exercises.length} activities',
                          ),
                          const SizedBox(height: 16),
                          LinearProgressIndicator(value: completed ? 1 : 0),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => Get.to(
                                () => LessonScreen(lesson: a1GreetingsLesson),
                              ),
                              icon: Icon(
                                completed
                                    ? Icons.replay_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                              label: Text(
                                completed ? 'Review lesson' : 'Start lesson',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.info_outline_rounded,
                        color: Color(0xFF238B00),
                      ),
                      title: const Text('Curriculum in progress'),
                      subtitle: const Text(
                        'This version includes one complete A1 lesson. Other levels unlock as verified lessons are added.',
                      ),
                      isThreeLine: true,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _levelName(String level) => switch (level) {
    'Pre-A1' => 'Starter',
    'A1' => 'Beginner',
    'A2' => 'Elementary',
    'B1' => 'Intermediate',
    'B2' => 'Upper intermediate',
    'C1' => 'Advanced',
    'C2' => 'Proficient',
    _ => 'Learner',
  };
}
