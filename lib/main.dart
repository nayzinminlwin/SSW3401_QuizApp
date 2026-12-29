import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(const MaterialApp(home: HomePage()));

class Question {
  final String text;
  final List<String> options;
  final int answer; // index of the correct option
  const Question(this.text, this.options, this.answer);
}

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

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Lab Task 3')),
        body: Center(
          child: FilledButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const QuizPage())),
            child: const Text('Start quiz'),
          ),
        ),
      );
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final tts = FlutterTts();
  final answers = <int>[]; // chosen option for each answered question
  double rate = 0.5;

  Future<void> speak() async {
    final q = questions[answers.length];
    await tts.stop();
    await tts.setSpeechRate(rate);
    await tts.speak('${q.text} ${q.options.join(', ')}');
  }

  void select(int option) {
    tts.stop();
    setState(() => answers.add(option));
  }

  void reset() {
    tts.stop();
    setState(answers.clear);
  }

  @override
  void dispose() {
    tts.stop(); // stop audio when leaving this screen
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i = answers.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: i == questions.length ? summary() : question(i),
      ),
    );
  }

  List<Widget> question(int i) => [
        Text('Question ${i + 1} of ${questions.length}'),
        const SizedBox(height: 12),
        Text(questions[i].text, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 12),
        for (final (n, option) in questions[i].options.indexed)
          OutlinedButton(onPressed: () => select(n), child: Text(option)),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          FilledButton(onPressed: speak, child: const Text('Play')),
          FilledButton(onPressed: tts.stop, child: const Text('Stop')),
        ]),
        const SizedBox(height: 12),
        Text('Speech rate: ${rate.toStringAsFixed(1)}'),
        Slider(
          value: rate,
          min: 0.1,
          max: 1.0,
          divisions: 9,
          onChanged: (v) => setState(() => rate = v),
          onChangeEnd: (_) => speak(), // replay at the new speed
        ),
      ];

  List<Widget> summary() {
    var score = 0;
    for (var i = 0; i < questions.length; i++) {
      if (answers[i] == questions[i].answer) score++;
    }
    return [
      Text('Your score: $score / ${questions.length}',
          style: const TextStyle(fontSize: 28)),
      const SizedBox(height: 16),
      FilledButton(onPressed: reset, child: const Text('Retake quiz')),
    ];
  }
}