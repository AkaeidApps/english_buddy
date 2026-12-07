import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/progress_repository.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = Get.find<ProgressRepository>();
    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: FutureBuilder<AppProgress>(
        future: repository.load(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final progress = snapshot.data ?? const AppProgress();
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Card(
                    color: const Color(0xFFE9F5FF),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.cloud_off_rounded, size: 32),
                          const SizedBox(height: 10),
                          Text(
                            'Offline learning',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Global and friends rankings require accounts and an online service. This guest profile stays on this device, so no other learners or rank are shown as if they were real.',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.person_rounded),
                      ),
                      title: const Text('Your local progress'),
                      subtitle: Text(
                        '${progress.completedLessonIds.length} lessons completed',
                      ),
                      trailing: Text(
                        '${progress.xp} XP',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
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
}
