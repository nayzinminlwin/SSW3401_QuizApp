# Quiz App — SSW3401 Lab Task 3

A Flutter application implementing a stateful multi-question interactive quiz with automated score calculation, instant reset, and on-device Text-to-Speech (TTS) narration using `flutter_tts`.

## Features

- **Interactive Quiz Engine (`QuizPage`)**:
  - Immutable `Question` data model (`text`, `options`, `answer`) with 5 Flutter/Dart multiple-choice questions.
  - Stateful progression tracked via `answers` (`List<int>`), with a `Question X of Y` counter and `LinearProgressIndicator`.
  - Clean transition to the summary view once all questions are answered, preventing out-of-bounds access.
- **Score Summary & Reset**:
  - Calculates the final score (`Your score: X / 5`) on completion.
  - **Retake quiz** button resets recorded answers, stops any active speech, and restarts from Question 1.
- **Text-to-Speech (TTS) Narration**:
  - Powered by [`flutter_tts`](https://pub.dev/packages/flutter_tts) (`^4.2.5`).
  - Automatically reads each question and its options aloud when entering a question or resetting.
  - **Play** and **Stop** controls for manual audio playback.
  - **Speech rate Slider** (`0.1` to `1.0`, 9 divisions) that updates the rate live and replays the current question at the new speed on release.
- **Lifecycle Management**:
  - `dispose()` stops TTS playback (`tts.stop()`) when navigating back from `QuizPage` to `HomePage`.
  - `mounted` checks guard async `speak()` calls after `await` delays.

## Project Structure

```text
quiz_app_lab3/
├── lib/
│   └── main.dart        # App entry point, Question model, HomePage, and QuizPage
├── pubspec.yaml         # Dependencies (flutter_tts, material_ui, cupertino_icons)
└── README.md
```

## Dependencies

- `flutter` (SDK `^3.14.0`)
- `flutter_tts: ^4.2.5`
- `material_ui: ^1.1.0`
- `cupertino_icons: ^1.0.8`

## Getting Started

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Run the app** (on a connected device or emulator with TTS support):
   ```bash
   flutter run
   ```
3. **Run static analysis:**
   ```bash
   flutter analyze
   ```
