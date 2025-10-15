import 'package:flutter/material.dart';

void main() {
  runApp(WorldQuizApp());
}

class WorldQuizApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: QuizPage(),
    );
  }
}

class QuizPage extends StatefulWidget {
  @override
  _QuizPageState createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int currentQuestionIndex = 0;
  int score = 0;

  final List<Map<String, Object>> questions = [
    {
      'question': 'What is the largest country in the world by area?',
      'options': ['China', 'USA', 'Russia', 'Canada'],
      'answer': 'Russia',
    },
    {
      'question': 'Which continent is known as the “Dark Continent”?',
      'options': ['Asia', 'Africa', 'Europe', 'Australia'],
      'answer': 'Africa',
    },
    {
      'question': 'What is the longest river in the world?',
      'options': ['Amazon', 'Nile', 'Yangtze', 'Mississippi'],
      'answer': 'Nile',
    },
    {
      'question': 'Which country has the most population?',
      'options': ['India', 'China', 'USA', 'Indonesia'],
      'answer': 'India',
    },
    {
      'question': 'Which is the smallest country in the world?',
      'options': ['Monaco', 'Vatican City', 'Maldives', 'San Marino'],
      'answer': 'Vatican City',
    },
  ];

  void checkAnswer(String selectedOption) {
    final correctAnswer = questions[currentQuestionIndex]['answer'] as String;

    if (selectedOption == correctAnswer) {
      score++;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Correct!'),
          backgroundColor: Colors.green,
          duration: Duration(milliseconds: 700),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Wrong! Correct answer: $correctAnswer'),
          backgroundColor: Colors.red,
          duration: Duration(milliseconds: 900),
        ),
      );
    }

    Future.delayed(Duration(milliseconds: 900), () {
      setState(() {
        if (currentQuestionIndex < questions.length - 1) {
          currentQuestionIndex++;
        } else {
          showResultDialog();
        }
      });
    });
  }

  void showResultDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text('🎉 Quiz Completed!'),
        content: Text('Your score: $score / ${questions.length}'),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                score = 0;
                currentQuestionIndex = 0;
              });
              Navigator.pop(context);
            },
            child: Text('Restart'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[currentQuestionIndex];
    final options = question['options'] as List<String>;

    return Scaffold(
      appBar: AppBar(
        title: Text('🌍 World Quiz'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Question ${currentQuestionIndex + 1} of ${questions.length}',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text(
              question['question'] as String,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 30),
            ...options.map((option) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.all(15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => checkAnswer(option),
                  child: Text(option, style: TextStyle(fontSize: 18)),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
