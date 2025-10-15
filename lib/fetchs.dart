import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:html_unescape/html_unescape.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: QuizPage(),
    );
  }
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  List quizzes = [];
  bool isLoading = true;
  int currentQuestionIndex = 0;
  int score = 0;
  int timeLeft = 30;
  Timer? timer;
  String? selectedAnswer;
  bool isAnswered = false;
  bool isCompleted = false;

  int? lastScore;
  int? totalQuestions;
  String? completedDate;

  final unescape = HtmlUnescape();
  List<Map<String, dynamic>> answerDetails = [];

  @override
  void initState() {
    super.initState();
    loadPreviousScore();
    fetchQuizData();
  }

  Future<void> fetchQuizData() async {
    try {
      final url = Uri.parse('https://opentdb.com/api.php?amount=10&type=multiple');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          quizzes = data['results'];
          isLoading = false;
          startTimer();
        });
      }
    } catch (e) {
      debugPrint("Error fetching quiz: $e");
    }
  }

  Future<void> loadPreviousScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      lastScore = prefs.getInt('last_score');
      totalQuestions = prefs.getInt('total_questions');
      completedDate = prefs.getString('completed_date');
    });
  }

  Future<void> saveQuizResult() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_score', score);
    await prefs.setInt('total_questions', quizzes.length);
    await prefs.setString('completed_date', DateTime.now().toString());

    List<String> history = prefs.getStringList('quiz_history') ?? [];
    Map<String, dynamic> result = {
      "score": score,
      "total": quizzes.length,
      "date": DateTime.now().toString(),
      "answers": answerDetails,
    };
    history.add(jsonEncode(result));
    await prefs.setStringList('quiz_history', history);
  }

  Future<void> openResultHistory() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList('quiz_history') ?? [];

    if (history.isEmpty) {
      showInfoDialog("No quiz history found.");
      return;
    }

    List<Map<String, dynamic>> results =
    history.map((item) => jsonDecode(item) as Map<String, dynamic>).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultHistoryPage(results: results),
      ),
    );
  }

  Future<void> clearStoredData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    setState(() {
      lastScore = null;
      totalQuestions = null;
      completedDate = null;
      isCompleted = false;
    });

    showInfoDialog("All saved results cleared successfully!");
  }

  void showInfoDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Info"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void startTimer() {
    timer?.cancel();
    timeLeft = 30;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (timeLeft > 0) {
        setState(() => timeLeft--);
      } else {
        skipQuestion();
      }
    });
  }

  void nextQuestion() async {
    if (currentQuestionIndex < quizzes.length - 1) {
      setState(() {
        currentQuestionIndex++;
        selectedAnswer = null;
        isAnswered = false;
      });
      startTimer();
    } else {
      timer?.cancel();
      await saveQuizResult();
      setState(() {
        isCompleted = true;
      });
    }
  }

  void checkAnswer(String answer) {
    if (isAnswered) return;

    final quiz = quizzes[currentQuestionIndex];
    final correctAnswer = quiz['correct_answer'];

    setState(() {
      selectedAnswer = answer;
      isAnswered = true;

      answerDetails.add({
        "question": quiz['question'],
        "selected": answer,
        "correct": correctAnswer,
        "isCorrect": answer == correctAnswer,
      });

      if (answer == correctAnswer) {
        score++;
      }
    });

    Future.delayed(const Duration(seconds: 1), nextQuestion);
  }

  void skipQuestion() {
    if (isAnswered) return;

    final quiz = quizzes[currentQuestionIndex];
    answerDetails.add({
      "question": quiz['question'],
      "selected": "Skipped",
      "correct": quiz['correct_answer'],
      "isCorrect": false,
    });

    nextQuestion();
  }

  // Insert correct answer according to a fixed pattern
  List<Widget> getAnswerButtons(Map quiz, int index) {
    List<String> incorrectAnswers = List<String>.from(quiz['incorrect_answers']);
    String correctAnswer = quiz['correct_answer'];

    // Pattern of correct answer positions: 3,1,4,2, etc.
    List<int> pattern = [2, 0, 3, 1]; // zero-indexed
    int position = pattern[index % pattern.length];

    List<String> answers = List.from(incorrectAnswers);
    answers.insert(position, correctAnswer);

    return answers.map((answer) {
      Color color = Colors.white;
      if (isAnswered) {
        if (answer == selectedAnswer) {
          color = (answer == correctAnswer) ? Colors.green : Colors.red;
        }
      }

      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.black,
            minimumSize: const Size(double.infinity, 60),
          ),
          onPressed: () => checkAnswer(answer),
          child: Text(
            unescape.convert(answer),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final quiz = quizzes[currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text("Question ${currentQuestionIndex + 1}/${quizzes.length}"),
        backgroundColor: Colors.deepPurple,
        actions: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Center(
              child: Text("⏱ $timeLeft s",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          IconButton(
            onPressed: openResultHistory,
            icon: const Icon(Icons.history),
            tooltip: "View Results",
          ),
          IconButton(
            onPressed: clearStoredData,
            icon: const Icon(Icons.delete_outline),
            tooltip: "Clear All Data",
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isCompleted)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "🎉 Quiz Completed!\nScore: $score / ${quizzes.length}\n"
                      "Completed: ${DateTime.now().toString().split(' ').first}",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            if (lastScore != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.purple[50],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "Last Score: $lastScore / $totalQuestions\n"
                      "Completed: ${completedDate?.split(' ').first}",
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            if (!isCompleted) ...[
              Text(
                unescape.convert(quiz['question']),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ...getAnswerButtons(quiz, currentQuestionIndex),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: skipQuestion,
                  icon: const Icon(Icons.skip_next),
                  label: const Text("Skip"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ResultHistoryPage extends StatelessWidget {
  final List<Map<String, dynamic>> results;
  const ResultHistoryPage({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Quiz Results"),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView.builder(
        itemCount: results.length,
        itemBuilder: (context, index) {
          final r = results[index];
          final answers = List<Map<String, dynamic>>.from(r['answers'] ?? []);
          return ExpansionTile(
            leading: const Icon(Icons.star, color: Colors.amber),
            title: Text("Score: ${r['score']} / ${r['total']}"),
            subtitle: Text("Date: ${r['date'].toString().split(' ').first}"),
            children: answers.map((a) {
              bool correct = a['isCorrect'] ?? false;
              return ListTile(
                title: Text(HtmlUnescape().convert(a['question'])),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        "Your Answer: ${HtmlUnescape().convert(a['selected'])}",
                        style: TextStyle(color: correct ? Colors.green : Colors.red)),
                    Text("Correct Answer: ${HtmlUnescape().convert(a['correct'])}"),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
