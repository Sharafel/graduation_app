import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ExamPage extends StatefulWidget {
  final String? jobTitle;
  final String userName;

  const ExamPage({super.key, this.jobTitle, required this.userName});

  @override
  State<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends State<ExamPage> {
  late List<Map<String, dynamic>> questions;
  late List<int?> selectedAnswers;

  int currentQuestion = 0;
  bool hasSubmitted = false;
  int score = 0;
  bool hasStarted = false;

  List<Map<String, dynamic>> getQuestions(String? jobTitle) {
    List<Map<String, dynamic>> defaultQuestions = [
      {
        "question": "What is a variable?",
        "answers": [
          "A fixed value",
          "A container to store data",
          "A loop",
          "A function",
        ],
        "correct": 1,
      },
      {
        "question": "Which language is used in Flutter?",
        "answers": ["Java", "Python", "Dart", "C++"],
        "correct": 2,
      },
      {
        "question": "What does == mean?",
        "answers": ["Assignment", "Comparison", "Loop", "Print"],
        "correct": 1,
      },
      {
        "question": "Which keyword is used for a loop?",
        "answers": ["if", "for", "print", "var"],
        "correct": 1,
      },
      {
        "question": "What is a function?",
        "answers": [
          "A variable",
          "A block of code that performs a task",
          "A loop",
          "A condition",
        ],
        "correct": 1,
      },
    ];

    return defaultQuestions;
  }

  @override
  void initState() {
    super.initState();
    questions = getQuestions(widget.jobTitle);
    selectedAnswers = List<int?>.filled(questions.length, null);
  }

  void selectAnswer(int index) {
    setState(() {
      selectedAnswers[currentQuestion] = index;
    });
  }

  void nextQuestion() {
    if (currentQuestion < questions.length - 1) {
      setState(() {
        currentQuestion++;
      });
    }
  }

  Future<void> saveResultToFirestore() async {
    try {
      await FirebaseFirestore.instance.collection('exam_results').add({
        'name': widget.userName,
        'jobTitle': widget.jobTitle,
        'score': score,
        'totalQuestions': questions.length,
        'submittedAt': Timestamp.now(),
      });

      debugPrint("Result Saved Successfully");
    } catch (e) {
      debugPrint("Firestore Error: $e");
    }
  }

  Future<void> submitExam() async {
    int correctAnswers = 0;

    for (int i = 0; i < questions.length; i++) {
      if (selectedAnswers[i] == questions[i]['correct']) {
        correctAnswers++;
      }
    }

    setState(() {
      hasSubmitted = true;
      score = correctAnswers;
    });

    await saveResultToFirestore();
  }

  void restartExam() {
    setState(() {
      currentQuestion = 0;
      selectedAnswers = List<int?>.filled(questions.length, null);
      hasSubmitted = false;
      hasStarted = false;
      score = 0;
    });
  }

  void startExam() {
    setState(() {
      hasStarted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final purple = Colors.purple;
    final question = questions[currentQuestion];
    final answerCount = (question["answers"] as List).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Exam'), backgroundColor: purple),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: !hasStarted
            ? Center(
                child: ElevatedButton(
                  onPressed: startExam,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    minimumSize: const Size(140, 48),
                  ),
                  child: const Text(
                    'Start Exam',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              )
            : hasSubmitted
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, size: 96, color: purple.shade400),
                    const SizedBox(height: 30),
                    Text(
                      'Your Score',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: purple,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      '$score / ${questions.length}',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: restartExam,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        minimumSize: const Size(140, 48),
                      ),
                      child: const Text('Restart Exam'),
                    ),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Question ${currentQuestion + 1}/${questions.length}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: purple,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Text(
                        question['question'],
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  ...List.generate(answerCount, (index) {
                    final isSelected =
                        selectedAnswers[currentQuestion] == index;

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7.0),
                      child: ElevatedButton(
                        onPressed: () {
                          selectAnswer(index);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSelected
                              ? purple
                              : purple.shade100,
                          foregroundColor: isSelected
                              ? Colors.white
                              : purple.shade700,
                          minimumSize: const Size(double.infinity, 52),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            question['answers'][index],
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                    );
                  }),

                  const Spacer(),

                  ElevatedButton(
                    onPressed: selectedAnswers[currentQuestion] != null
                        ? () async {
                            if (currentQuestion == questions.length - 1) {
                              await submitExam();
                            } else {
                              nextQuestion();
                            }
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      minimumSize: const Size(100, 50),
                    ),
                    child: Text(
                      currentQuestion == questions.length - 1
                          ? 'Submit'
                          : 'Next',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
