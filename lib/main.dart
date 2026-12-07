import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/theme/app_theme.dart';
import 'data/progress_repository.dart';
import 'modules/onboarding/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    EnglishBuddyApp(
      progressRepository: SharedPreferencesProgressRepository(preferences),
    ),
  );
}

class EnglishBuddyApp extends StatelessWidget {
  const EnglishBuddyApp({super.key, required this.progressRepository});

  final ProgressRepository progressRepository;

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'English Buddy',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    initialBinding: BindingsBuilder(() {
      if (!Get.isRegistered<ProgressRepository>()) {
        Get.put<ProgressRepository>(progressRepository, permanent: true);
      }
    }),
    home: const WelcomeScreen(),
  );
}
