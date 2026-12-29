import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

// Entry point: launch the app with HomePage as the initial route.
void main() => runApp(MaterialApp(
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const HomePage(),
    ));

// Immutable data model representing a single multiple-choice quiz question.
class Question {
  final String text; // Question prompt displayed to the user.
  final List<String> options; // Available answer choices.
  final int answer; // Zero-based index of the correct choice in `options`.
  const Question(this.text, this.options, this.answer);
}

// Static list of quiz questions; `const` allows compile-time allocation.
const questions = [
  Question('Which language does Flutter use?', ['Java', 'Dart', 'Swift'], 1),
  Question('Which method releases resources in a State?',
      ['dispose', 'build', 'initState'], 0),
  Question('Which method rebuilds the UI after a state change?',
      ['runApp', 'main', 'setState'], 2),
  Question('Which file lists a Flutter project\'s packages?',
      ['main.dart', 'pubspec.yaml', 'README.md'], 1),
  Question('What does TTS stand for?',
      ['Text-to-Speech', 'Tap-to-Start', 'Time-to-Sync'], 0),
];

// Landing screen that introduces the quiz and navigates to QuizPage.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Lab Task 3')),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.quiz_rounded,
                size: 96, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            const Text('Flutter Quiz', style: TextStyle(fontSize: 32)),
            Text('${questions.length} questions with audio narration'),
            const SizedBox(height: 32),
            FilledButton.icon(
              // Push QuizPage onto the navigation stack when tapped.
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const QuizPage())),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start quiz'),
            ),
          ]),
        ),
      );
}

// Interactive quiz screen holding mutable answer progress and TTS settings.
class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final tts = FlutterTts(); // Text-to-Speech engine instance.
  final answers = <int>[]; // Selected option index for each answered question; its length tracks the current question.
  double rate = 0.5; // TTS playback speed (0.1 = slowest, 1.0 = fastest).

  // Reads the current question and its options aloud using the configured speech rate.
  Future<void> speak() async {
    final q = questions[answers.length];
    await tts.stop();
    await Future.delayed(const Duration(milliseconds: 300)); // let the engine finish stopping
    if (!mounted) return; // don't speak if you've already left the screen
    await tts.setSpeechRate(rate);
    await tts.speak('${q.text} ${q.options.join(', ')}');
  }

  @override
  void initState() {
    super.initState();
    speak(); // Automatically read the first question when the quiz starts.
  }

  // Records the user's chosen option and advances to the next question or summary.
  void select(int option) {
    setState(() => answers.add(option));
    if (answers.length < questions.length) {
      speak(); // speak() already stops the old audio first
    } else {
      tts.stop(); // Last question answered, so just go quiet.
    }
  }

  // Clears recorded answers to restart the quiz from the first question.
  void reset() {
    tts.stop();
    setState(answers.clear);
    speak(); // Read the first question again after resetting.
  }

  @override
  void dispose() {
    tts.stop(); // Stop audio when leaving this screen so TTS does not play in the background.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i = answers.length; // Current question index (equals `questions.length` once finished).
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        // Render the final score view after all questions are answered, otherwise render the active question.
        children: i == questions.length ? summary() : question(i),
      ),
    );
  }

  // Builds the UI for question `i`, including answer buttons, TTS controls, and speech-rate slider.
  List<Widget> question(int i) => [
        Text('Question ${i + 1} of ${questions.length}'), // Progress indicator (1-based for display).
        const SizedBox(height: 8),
        LinearProgressIndicator(value: i / questions.length, minHeight: 8),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(questions[i].text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22)),
          ),
        ),
        const SizedBox(height: 16),
        // `.indexed` pairs each option string with its index `n` so tapping passes the right choice index.
        for (final (n, option) in questions[i].options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)),
              onPressed: () => select(n),
              child: Text(option),
            ),
          ),
        const SizedBox(height: 24),
        // Playback controls for reading the question aloud or stopping speech.
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          FilledButton.icon(
              onPressed: speak,
              icon: const Icon(Icons.volume_up),
              label: const Text('Play')),
          FilledButton.tonalIcon(
              onPressed: tts.stop,
              icon: const Icon(Icons.stop),
              label: const Text('Stop')),
        ]),
        const SizedBox(height: 12),
        Text('Speech rate: ${rate.toStringAsFixed(1)}'), // Show current rate rounded to one decimal place.
        Slider(
          value: rate,
          min: 0.1,
          max: 1.0,
          divisions: 9, // Snaps slider to 0.1 increments between 0.1 and 1.0.
          onChanged: (v) => setState(() => rate = v), // Update label live while dragging.
          onChangeEnd: (_) => speak(), // Replay at the new speed once the user releases the slider.
        ),
      ];

  // Computes the total score and builds the end-of-quiz summary view.
  List<Widget> summary() {
    var score = 0;
    for (var i = 0; i < questions.length; i++) {
      if (answers[i] == questions[i].answer) score++;
    }
    return [
      const SizedBox(height: 48),
      const Icon(Icons.emoji_events, size: 96, color: Colors.amber),
      const SizedBox(height: 16),
      Text('Your score: $score / ${questions.length}',
          textAlign: TextAlign.center, style: const TextStyle(fontSize: 28)),
      const SizedBox(height: 24),
      FilledButton.icon(
          onPressed: reset,
          icon: const Icon(Icons.refresh),
          label: const Text('Retake quiz')),
    ];
  }
}