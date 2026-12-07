# English Buddy

English Buddy is a Flutter learning app using GetX, Material 3 and a green-and-white theme. The repository began as the stock Flutter counter template; this implementation replaces that demo with a working guest onboarding and first-lesson journey.

## Current implemented slice

- Guest entry with native-language and CEFR starting-level selection.
- Original vector parrot mascot and responsive welcome/dashboard/lesson screens.
- A1 “Greetings and introductions” lesson with objectives, four vocabulary entries, a grammar explanation, and ten varied practice prompts (multiple choice, true/false, fill-in-the-blank choices, translation and reading comprehension).
- Incorrect-answer feedback includes the answer, a plain-language explanation and another example; learners may retry.
- Lesson results include first-try performance, mistakes reviewed and XP.
- Local persistence for language, level, XP, streak and completed lesson IDs using SharedPreferences. Duplicate lesson completion does not award XP again.
- Widget and repository tests cover guest onboarding, answer feedback, lesson completion and XP idempotency.

## Run and verify

```sh
flutter pub get
flutter analyze
flutter test
```

## Audit and remaining scope

See [docs/IMPLEMENTATION_STATUS.md](docs/IMPLEMENTATION_STATUS.md) for the initial gap report and an explicit implementation/deferred-feature breakdown. This repository does not yet contain production Firebase configuration, user authentication, cloud synchronization, a complete A1–C2 curriculum, or the full vocabulary/grammar/speaking/listening/reading/writing/translation academies. Do not treat the current slice as the finished global platform.
