import 'package:flutter/material.dart';

class ExamPage extends StatefulWidget {
  final String? jobTitle;
  const ExamPage({super.key, this.jobTitle});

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

  // Function to get questions based on the job title
  List<Map<String, dynamic>> getQuestions(String? jobTitle) {
    List<Map<String, dynamic>> uiuxQuestions = [
      {
        "question":
            "How many principles of good design has Dieter Rams defined?",
        "answers": ["10", "12", "7"],
        "correct": 0,
      },
      {
        "question":
            "What does the letter 'E' stand for in Google's HEART framework?",
        "answers": ["Engagement", "Experience", "Empathy"],
        "correct": 0,
      },
      {
        "question": "How many usability heuristics did Jakob Nielsen define?",
        "answers": ["10", "7", "12"],
        "correct": 0,
      },
      {
        "question": "What was the codename for Adobe XD?",
        "answers": [
          "Project Barneyscan XP",
          "Project Comet",
          "Project Fast Eddy",
        ],
        "correct": 1,
      },
      {
        "question": "The spacing inside a UI element is called?",
        "answers": ["Gutter", "Padding", "Margin"],
        "correct": 1,
      },
      {
        "question": "When was the first GUI prototype created?",
        "answers": ["1993", "1973", "1983"],
        "correct": 1,
      },
      {
        "question": "Who wrote the book 'Designing Interactions'?",
        "answers": ["Bill Moggridge", "Alan Cooper", "Steve Krug"],
        "correct": 0,
      },
      {
        "question": "Which is a Microsoft Inclusive Design principle?",
        "answers": [
          "Use descriptive ALT tags",
          "Perceivability",
          "Solve for one, extend to many",
        ],
        "correct": 2,
      },
      {
        "question": "The idea that we can hold 7±2 items in memory is called?",
        "answers": ["Zeigarnik Effect", "Law of Prägnanz", "Miller’s Law"],
        "correct": 2,
      },
      {
        "question": "Who designed Georgia, Verdana, and Tahoma?",
        "answers": ["Stanley Morison", "Tobias Frere-Jones", "Matthew Carter"],
        "correct": 2,
      },
    ];

    List<Map<String, dynamic>> dataQuestions = [
      {
        "question": "What is A/B testing?",
        "answers": [
          "A method to test database performance",
          "A randomized experiment with two variants, A and B, to compare performance",
          "A type of data storage",
          "A method to check code for bugs",
        ],
        "correct": 1,
      },
      {
        "question":
            "Linear Regression is what type of machine learning algorithm?",
        "answers": [
          "Supervised Learning",
          "Unsupervised Learning",
          "Reinforcement Learning",
          "Semi-Supervised Learning",
        ],
        "correct": 0,
      },
      {
        "question": "In machine learning, what is 'overfitting'?",
        "answers": [
          "When a model is too simple to capture the underlying pattern",
          "When a model has too few features",
          "When a model performs well on training data but poorly on new data",
          "When data is not cleaned properly",
        ],
        "correct": 2,
      },
      {
        "question": "A Random Forest is an ensemble method that uses multiple?",
        "answers": [
          "Linear Regressions",
          "Decision Trees",
          "Neural Networks",
          "Support Vector Machines",
        ],
        "correct": 1,
      },
      {
        "question":
            "Creating new input variables from existing data is called?",
        "answers": [
          "Feature Scaling",
          "Feature Selection",
          "Feature Engineering",
          "Feature Encoding",
        ],
        "correct": 2,
      },
      {
        "question": "Which is an unsupervised learning algorithm?",
        "answers": [
          "K-Means Clustering",
          "K-Nearest Neighbors",
          "Linear Regression",
          "Decision Tree",
        ],
        "correct": 0,
      },
      {
        "question": "What does ETL stand for?",
        "answers": [
          "Execute, Test, Launch",
          "Estimate, Test, Learn",
          "Extract, Transform, Load",
          "Extract, Test, Load",
        ],
        "correct": 2,
      },
      {
        "question": "Which technology is used for Big Data processing?",
        "answers": ["SQL", "Excel", "SQLite", "Apache Spark"],
        "correct": 3,
      },
      {
        "question": "What is a confusion matrix used for?",
        "answers": [
          "Summarizing classification performance",
          "Visualizing correlation",
          "Plotting time series",
          "Managing databases",
        ],
        "correct": 0,
      },
      {
        "question": "In Big Data, what does 'Velocity' mean?",
        "answers": [
          "Types of data",
          "Speed of data processing",
          "Data accuracy",
          "Data size",
        ],
        "correct": 1,
      },
    ];

    List<Map<String, dynamic>> cyberQuestions = [
      {
        "question": "What is malware in cyber security?",
        "answers": [
          "A type of scam email",
          "Software designed to interfere with a computer",
          "An attack to access files",
          "Pretending to be someone else",
        ],
        "correct": 1,
      },
      {
        "question": "What is the purpose of a CAPTCHA?",
        "answers": [
          "Detect malware",
          "Authenticate users",
          "Prevent automated bots",
          "Encrypt data",
        ],
        "correct": 2,
      },
      {
        "question": "Accessing a system without username/password is called?",
        "answers": [
          "Null Session",
          "Blank Session",
          "Admin Session",
          "Bot Session",
        ],
        "correct": 0,
      },
      {
        "question": "What is the purpose of a sandbox?",
        "answers": [
          "Password storage",
          "Isolate and analyze programs",
          "Playground for hackers",
          "Protect from phishing",
        ],
        "correct": 1,
      },
      {
        "question": "A network of infected computers is called?",
        "answers": ["Rootkit", "Operating System", "Botnet", "DDoS"],
        "correct": 2,
      },
      {
        "question": "What is a computer network?",
        "answers": [
          "Internet provider",
          "Quantum computer",
          "Connected devices",
          "Fiber cables",
        ],
        "correct": 2,
      },
      {
        "question": "What is a firewall?",
        "answers": [
          "Protective suit",
          "Physical barrier",
          "System that controls network traffic",
          "Cooling software",
        ],
        "correct": 2,
      },
      {
        "question": "Which software locks files and asks for money?",
        "answers": ["Worm", "Trojan", "Ransomware", "Browser Hijacker"],
        "correct": 2,
      },
      {
        "question": "What is the purpose of a VPN?",
        "answers": [
          "Speed up internet",
          "Encrypt communication",
          "Block websites",
          "Boost Wi-Fi",
        ],
        "correct": 1,
      },
      {
        "question": "Which worm affected SQL servers?",
        "answers": [
          "SQL Slammer",
          "Storm Worm",
          "SQL Michelangelo",
          "The Great Worm",
        ],
        "correct": 0,
      },
    ];

    // Default questions for jobs other than UI/UX Designer, Data Analyst, and Cyber Security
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
        "question": "What does this code print? int x = 5; print(x + 2);",
        "answers": ["5", "7", "2", "Error"],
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
      {
        "question": "What does == mean?",
        "answers": ["Assignment", "Comparison", "Loop", "Print"],
        "correct": 1,
      },
      {
        "question": "Which data type is used for text?",
        "answers": ["int", "double", "String", "bool"],
        "correct": 2,
      },
      {
        "question": "What will be the output? if (true) { print(\"Hello\"); }",
        "answers": ["Nothing", "Error", "Hello", "False"],
        "correct": 2,
      },
      {
        "question": "What is an array (list)?",
        "answers": [
          "Single value",
          "Multiple values stored together",
          "Function",
          "Condition",
        ],
        "correct": 1,
      },
      {
        "question": "What is the result of 10 % 3?",
        "answers": ["3", "1", "0", "10"],
        "correct": 1,
      },
    ];

    if (jobTitle == "UI/UX Designer") {
      return uiuxQuestions;
    } else if (jobTitle == "Data Analyst") {
      return dataQuestions;
    } else if (jobTitle == "Cyber Security") {
      return cyberQuestions;
    }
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

  void submitExam() {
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
                              : purple.shade100, // Highlight selected
                          foregroundColor: isSelected
                              ? Colors.white
                              : purple.shade700,
                          minimumSize: const Size(double.infinity, 52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          side: isSelected
                              ? BorderSide(color: purple, width: 2)
                              : null,
                          elevation: isSelected ? 4 : 0,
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
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: selectedAnswers[currentQuestion] != null
                              ? () {
                                  if (currentQuestion == questions.length - 1) {
                                    submitExam();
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
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
