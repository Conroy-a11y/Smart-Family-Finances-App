// Smart Family Finance - single-file Flutter example
// Save as `lib/main.dart` in a new Flutter project.

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ----------------------- Models -----------------------
class Lesson {
  final String id;
  final String title;
  final String body;
  final List<QuizQuestion> quiz;

  Lesson({
    required this.id,
    required this.title,
    required this.body,
    required this.quiz,
  });
}

class QuizQuestion {
  final String q;
  final List<String> choices;
  final int correctIndex;

  QuizQuestion({
    required this.q,
    required this.choices,
    required this.correctIndex,
  });
}

// ----------------------- Sample Data -----------------------
final sampleLessons = <Lesson>[
  Lesson(
    id: 'l1',
    title: 'Needs vs Wants',
    body:
        'Learn the difference between needs (things you must have) and wants (nice-to-haves).',
    quiz: [
      QuizQuestion(
        q: 'Which is a need?',
        choices: ['Video game', 'Bread', 'Toy'],
        correctIndex: 1,
      ),
      QuizQuestion(
        q: 'Which is a want?',
        choices: ['Electricity', 'Clothes', 'Candy'],
        correctIndex: 2,
      ),
    ],
  ),
  Lesson(
    id: 'l2',
    title: 'Saving Money',
    body:
        'Saving means putting money away to use later for goals or emergencies.',
    quiz: [
      QuizQuestion(
        q: 'What is a savings goal?',
        choices: [
          'Buy a toy tomorrow',
          'Save for rainy day',
          'Spend all money',
        ],
        correctIndex: 1,
      ),
    ],
  ),
  Lesson(
    id: 'l3',
    title: 'Budgeting Basics',
    body:
        'A budget is a plan that shows how you will use money for needs, wants, and savings.',
    quiz: [
      QuizQuestion(
        q: 'What does a budget help you do?',
        choices: ['Plan spending', 'Ignore bills', 'Make unlimited money'],
        correctIndex: 0,
      ),
    ],
  ),
];

// ----------------------- Providers -----------------------
class ProgressProvider extends ChangeNotifier {
  // track completed lesson ids and quiz scores
  Set<String> completedLessons = {};
  Map<String, int> quizScores = {}; // lessonId -> correct count

  SharedPreferences? _prefs;
  static const _kCompleted = 'completed_lessons';
  static const _kScores = 'quiz_scores';

  ProgressProvider() {
    _load();
  }

  Future<void> _load() async {
    _prefs = await SharedPreferences.getInstance();
    final comp = _prefs!.getStringList(_kCompleted) ?? [];
    completedLessons = comp.toSet();

    final scoresJson = _prefs!.getString(_kScores);
    if (scoresJson != null) {
      final Map<String, dynamic> decoded = jsonDecode(scoresJson);
      quizScores = decoded.map((k, v) => MapEntry(k, v as int));
    }
    notifyListeners();
  }

  Future<void> markLessonCompleted(String lessonId) async {
    completedLessons.add(lessonId);
    await _prefs?.setStringList(_kCompleted, completedLessons.toList());
    notifyListeners();
  }

  Future<void> setQuizScore(String lessonId, int correct) async {
    quizScores[lessonId] = correct;
    await _prefs?.setString(_kScores, jsonEncode(quizScores));
    notifyListeners();
  }

  int totalXP() {
    // simple XP: 10 per lesson + 5 per correct answer
    int xp = 0;
    xp += completedLessons.length * 10;
    quizScores.forEach((k, v) => xp += v * 5);
    return xp;
  }
}

// ----------------------- App -----------------------
void main() {
  runApp(const SmartFamilyFinanceApp());
}

class SmartFamilyFinanceApp extends StatelessWidget {
  const SmartFamilyFinanceApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProgressProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Smart Family Finance',
        theme: ThemeData(primarySwatch: Colors.green, useMaterial3: true),
        home: const HomeScreen(),
      ),
    );
  }
}

// ----------------------- Home / Dashboard -----------------------
class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progress = Provider.of<ProgressProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Family Finance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'Smart Family Finance',
              applicationVersion: '1.0.0',
              children: const [
                Text(
                  'Learn money skills together — simple, fun, and family-friendly.',
                ),
              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            const Text(
              'Family Dashboard',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // XP and progress bar
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total XP', style: TextStyle(fontSize: 16)),
                        const SizedBox(height: 6),
                        Text(
                          '${progress.totalXP()}',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Badges earned'),
                        const SizedBox(height: 6),
                        Row(
                          children: List.generate(
                            progress.completedLessons.length.clamp(0, 3),
                            (i) => const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4.0),
                              child: Icon(Icons.emoji_events_outlined),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
            // Quick actions
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LessonListScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.book),
                    label: const Text('Lessons'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FamilyGoalScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.savings),
                    label: const Text('Family Goal'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            const Text(
              'Recent Activity',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: sampleLessons
                    .map(
                      (l) => ListTile(
                        title: Text(l.title),
                        subtitle: Text(
                          l.body,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: progress.completedLessons.contains(l.id)
                            ? const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              )
                            : ElevatedButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        LessonDetailScreen(lesson: l),
                                  ),
                                ),
                                child: const Text('Start'),
                              ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------- Lesson List & Detail -----------------------
class LessonListScreen extends StatelessWidget {
  const LessonListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lessons')),
      body: ListView.builder(
        itemCount: sampleLessons.length,
        itemBuilder: (context, i) {
          final l = sampleLessons[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ListTile(
              leading: CircleAvatar(child: Text(l.title.substring(0, 1))),
              title: Text(l.title),
              subtitle: Text(
                l.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LessonDetailScreen(lesson: l),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class LessonDetailScreen extends StatelessWidget {
  final Lesson lesson;
  const LessonDetailScreen({Key? key, required this.lesson}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progress = Provider.of<ProgressProvider>(context);
    final completed = progress.completedLessons.contains(lesson.id);

    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lesson.body, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.quiz),
                  label: const Text('Take Quiz'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizScreen(lesson: lesson),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.check),
                  label: Text(completed ? 'Completed' : 'Mark Done'),
                  onPressed: completed
                      ? null
                      : () async {
                          await progress.markLessonCompleted(lesson.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Lesson marked complete!'),
                            ),
                          );
                        },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------- Quiz Screen -----------------------
class QuizScreen extends StatefulWidget {
  final Lesson lesson;
  const QuizScreen({Key? key, required this.lesson}) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int _correct = 0;
  List<int?> answers = [];

  @override
  void initState() {
    super.initState();
    answers = List.filled(widget.lesson.quiz.length, null);
  }

  void _choose(int choice) {
    setState(() {
      answers[_index] = choice;
      if (choice == widget.lesson.quiz[_index].correctIndex) _correct++;
    });
  }

  void _next() {
    if (_index < widget.lesson.quiz.length - 1) {
      setState(() => _index++);
    } else {
      // finished
      final progress = Provider.of<ProgressProvider>(context, listen: false);
      progress.setQuizScore(widget.lesson.id, _correct);
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Quiz Complete'),
          content: Text(
            'You got $_correct / ${widget.lesson.quiz.length} correct!',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.lesson.quiz[_index];
    return Scaffold(
      appBar: AppBar(title: Text('Quiz: ${widget.lesson.title}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Question ${_index + 1} of ${widget.lesson.quiz.length}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(q.q, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 16),
            ...List.generate(q.choices.length, (i) {
              final selected = answers[_index] == i;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(String.fromCharCode(65 + i)),
                  ),
                  title: Text(q.choices[i]),
                  trailing: selected ? const Icon(Icons.check_circle) : null,
                  onTap: () => _choose(i),
                ),
              );
            }),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: answers[_index] == null ? null : _next,
                    child: Text(
                      _index < widget.lesson.quiz.length - 1
                          ? 'Next'
                          : 'Finish',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------- Family Goal Screen -----------------------
class FamilyGoalScreen extends StatefulWidget {
  const FamilyGoalScreen({Key? key}) : super(key: key);

  @override
  State<FamilyGoalScreen> createState() => _FamilyGoalScreenState();
}

class _FamilyGoalScreenState extends State<FamilyGoalScreen> {
  double progress = 0.2; // sample progress
  final TextEditingController _goalController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Family Piggy Bank')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Set a family savings goal',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _goalController,
              decoration: const InputDecoration(
                hintText: 'e.g., Save for a picnic',
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() => progress = (progress + 0.1).clamp(0.0, 1.0));
                  },
                  child: const Text('Add R10'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    setState(() => progress = 0.0);
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Tip for parents',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Talk with your children about the goal and celebrate small milestones.',
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------- End -----------------------

/*
Notes & next steps:
- This is a single-file example to get you started. For production, split into multiple files (models/, providers/, screens/).
- Replace SharedPreferences with Firestore for multi-device sync.
- Add authentication (Firebase Auth) for parent/child accounts.
- Add animations (Lottie/Rive) and audio for young children.
- Add localization (easy-to-understand language for different regions).
*/
