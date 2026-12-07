import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/parrot_mascot.dart';
import '../../data/progress_repository.dart';
import '../navigation/main_navigation_shell.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const ParrotMascot(size: 190),
                const SizedBox(height: 12),
                Text(
                  'English Buddy',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontSize: 34),
                ),
                const SizedBox(height: 8),
                Text(
                  'Learn English. Speak Confidently.',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'A friendly, free path from your first words to fluent English.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () =>
                        Get.to(() => const LanguageSelectionScreen()),
                    child: const Text('Continue as Guest'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'No account needed to start learning.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  static const languages = [
    'বাংলা',
    'Español',
    'العربية',
    'हिन्दी',
    'Français',
    'English',
  ];
  String selected = 'English';

  @override
  void initState() {
    super.initState();
    Get.find<ProgressRepository>().load().then((progress) {
      if (mounted) setState(() => selected = progress.nativeLanguage);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your learning language')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Choose your language',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'We’ll use it for explanations and translations.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              RadioGroup<String>(
                groupValue: selected,
                onChanged: (value) {
                  if (value != null) setState(() => selected = value);
                },
                child: Column(
                  children: [
                    for (final language in languages)
                      Card(
                        child: RadioListTile<String>(
                          value: language,
                          title: Text(language),
                          activeColor: const Color(0xFF238B00),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FilledButton(
          onPressed: () =>
              Get.to(() => LevelSelectionScreen(language: selected)),
          child: const Text('Continue'),
        ),
      ),
    ),
  );
}

class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({super.key, required this.language});

  final String language;

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  static const levels = <(String, String)>[
    ('A1', 'Beginner'),
    ('A2', 'Elementary'),
    ('B1', 'Intermediate'),
    ('B2', 'Upper intermediate'),
    ('C1', 'Advanced'),
    ('C2', 'Proficient'),
  ];
  String selected = 'A1';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your starting point')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Choose your English level',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'You can change your level at any time.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              RadioGroup<String>(
                groupValue: selected,
                onChanged: (value) {
                  if (value != null) setState(() => selected = value);
                },
                child: Column(
                  children: [
                    for (final level in levels)
                      Card(
                        child: RadioListTile<String>(
                          value: level.$1,
                          title: Text('${level.$1}  ${level.$2}'),
                          activeColor: const Color(0xFF238B00),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FilledButton(
          onPressed: () async {
            await Get.find<ProgressRepository>().savePreferences(
              nativeLanguage: widget.language,
              level: selected,
            );
            Get.offAll(() => const MainNavigationShell());
          },
          child: const Text('Start learning'),
        ),
      ),
    ),
  );
}
