import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/parrot_mascot.dart';
import '../../data/curriculum/a1_greetings.dart';
import '../../data/progress_repository.dart';
import '../lessons/lesson_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = Get.find<ProgressRepository>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('English Buddy'),
        actions: [
          FutureBuilder<AppProgress>(
            future: repository.load(),
            builder: (context, snapshot) {
              final progress = snapshot.data;
              if (progress == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: 18),
                child: Center(
                  child: Text(
                    '⭐ ${progress.xp} XP',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<AppProgress>(
        future: repository.load(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final progress = snapshot.data ?? const AppProgress();
          return LayoutBuilder(
            builder: (context, constraints) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: constraints.maxWidth > 700 ? 32 : 20,
                    vertical: 18,
                  ),
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your next step starts here',
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text('A little practice makes a big difference.'),
                            ],
                          ),
                        ),
                        const ParrotMascot(size: 100),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _DailyGoalCard(progress: progress),
                    const SizedBox(height: 22),
                    Text(
                      '${progress.level}  ${_levelName(progress.level)}',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Unit 1 · First conversations',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.waving_hand_rounded,
                                  color: Color(0xFF238B00),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'A1 · Lesson 1',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF238B00),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              a1GreetingsLesson.title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 7),
                            Text(
                              'Learn useful greetings, introductions, and a simple “I am” sentence.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () => Get.to(
                                  () => LessonScreen(lesson: a1GreetingsLesson),
                                ),
                                icon: Icon(
                                  progress.completedLessonIds.contains(
                                        a1GreetingsLesson.id,
                                      )
                                      ? Icons.replay_rounded
                                      : Icons.play_arrow_rounded,
                                ),
                                label: Text(
                                  progress.completedLessonIds.contains(
                                        a1GreetingsLesson.id,
                                      )
                                      ? 'Review lesson'
                                      : 'Start lesson',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.auto_stories_rounded,
                              color: Color(0xFF238B00),
                              size: 28,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'What you will learn',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Vocabulary • grammar • guided practice • review',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

String _levelName(String level) => switch (level) {
  'A1' => 'Beginner',
  'A2' => 'Elementary',
  'B1' => 'Intermediate',
  'B2' => 'Upper intermediate',
  'C1' => 'Advanced',
  'C2' => 'Proficient',
  _ => 'Learner',
};

class _DailyGoalCard extends StatelessWidget {
  const _DailyGoalCard({required this.progress});

  final AppProgress progress;

  @override
  Widget build(BuildContext context) => Card(
    color: const Color(0xFFE9F8D8),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            color: Color(0xFFE87518),
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${progress.currentStreak} day streak',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                const Text('Daily goal · 1 lesson'),
              ],
            ),
          ),
          const Icon(
            Icons.check_circle_outline_rounded,
            color: Color(0xFF238B00),
          ),
        ],
      ),
    ),
  );
}
