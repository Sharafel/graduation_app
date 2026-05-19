import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ExamPage extends StatefulWidget {
  final String? jobTitle;
  final String userName;

  const ExamPage({super.key, this.jobTitle, required this.userName});

  @override
  State<ExamPage> createState() => _ExamPageState();
}

// أضفنا TickerProviderStateMixin لكي يعمل المؤقت التنازلي بكفاءة عالية
class _ExamPageState extends State<ExamPage> with TickerProviderStateMixin {
  late List<Map<String, dynamic>> questions;
  late List<int?> selectedAnswers;

  int currentQuestion = 0;
  bool hasSubmitted = false;
  int score = 0;
  bool hasStarted = false;

  // تعريف متحكم المؤقت التنازلي
  late AnimationController _timerController;

  // حفظ النتيجة مع اسم المستخدم والوظيفة (بدون أي تعديل)
  Future<void> _saveResultToFirebase(int finalScore) async {
    try {
      await FirebaseFirestore.instance.collection('exam_results').add({
        'userName': widget.userName,
        'jobTitle': widget.jobTitle ?? "General",
        'score': finalScore,
        'totalQuestions': questions.length,
        'date': FieldValue.serverTimestamp(),
      });
      print("Result saved successfully for ${widget.userName}!");
    } catch (e) {
      print("Error saving result: $e");
    }
  }

  // دالة الأسئلة الخاصة بك (تم الاحتفاظ بها كاملة بدون تعديل حرف واحد)
  List<Map<String, dynamic>> getQuestions(String? jobTitle) {
    final title = jobTitle?.trim();

    List<Map<String, dynamic>> uiuxQuestions = [
      {
        "question":
            "How many principles of good design has Dieter Rams defined?",
        "answers": ["10", "12", "7"],
        "correct": 0,
      },
      {
        "question": "What does the acronym 'UX' stand for?",
        "answers": [
          "Ultimate Experience",
          "User Experience",
          "Universal Exchange",
          "User Exploration",
        ],
        "correct": 1,
      },
      {
        "question": "Which of the following is NOT a Gestalt principle?",
        "answers": ["Similarity", "Contrast", "Proximity", "Closure"],
        "correct": 1,
      },
      {
        "question": "Which tool is widely used for prototyping UI designs?",
        "answers": ["Figma", "MySQL", "Git", "Nginx"],
        "correct": 0,
      },
      {
        "question": "What's the primary goal of usability testing?",
        "answers": [
          "To test security holes",
          "To see if users can use the product effectively",
          "To measure font sizes",
          "To analyze financial cost",
        ],
        "correct": 1,
      },
      {
        "question": "What color model is used for web design?",
        "answers": ["CMYK", "RGB", "Pantone", "Grayscale"],
        "correct": 1,
      },
      {
        "question": "Wireframes are used to:",
        "answers": [
          "Show high-fidelity visuals of a design",
          "Quickly outline layout and structure without detailed graphics",
          "Measure application speed",
          "Perform code linting",
        ],
        "correct": 1,
      },
      {
        "question": "Which technique helps improve accessibility?",
        "answers": [
          "Using low-contrast text",
          "Descriptive alt text for images",
          "Omitting subtitles for videos",
          "Fixed font sizes",
        ],
        "correct": 1,
      },
      {
        "question": "What is a design system?",
        "answers": [
          "A backend framework",
          "A collection of reusable components and guidelines",
          "A color palette only",
          "A type of database",
        ],
        "correct": 1,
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
        "question": "Which language is used for querying databases?",
        "answers": ["SQL", "HTML", "CSS", "Python"],
        "correct": 0,
      },
      {
        "question": "What does 'ETL' stand for?",
        "answers": [
          "Extract, Transform, Load",
          "Evaluate, Test, Launch",
          "Edit, Transfer, Learn",
          "Encrypt, Transfer, Log",
        ],
        "correct": 0,
      },
      {
        "question":
            "Which chart is best for displaying the relationship between two numeric variables?",
        "answers": ["Scatter plot", "Pie chart", "Bar chart", "Tree map"],
        "correct": 0,
      },
      {
        "question": "What’s the purpose of cleaning data?",
        "answers": [
          "To print more spreadsheets",
          "To remove or correct inaccurate records",
          "To speed up the processor",
          "To improve WiFi",
        ],
        "correct": 1,
      },
      {
        "question":
            "Which library is commonly used for data analysis in Python?",
        "answers": ["Pandas", "NumPy", "React", "TensorFlow"],
        "correct": 0,
      },
      {
        "question": "What is data visualization?",
        "answers": [
          "Sorting files alphabetically",
          "Encoding data into images for security",
          "Representing data through graphics like charts",
          "Deleting duplicate data entries",
        ],
        "correct": 2,
      },
      {
        "question": "What does the 'mean' represent in data?",
        "answers": [
          "The difference between the largest and smallest value",
          "The most frequently occurring value",
          "The average value",
          "The rarest value",
        ],
        "correct": 2,
      },
      {
        "question": "A data warehouse is:",
        "answers": [
          "A program for cleaning data",
          "A centralized repository for integrated data",
          "A file system for system logs",
          "A backup archive for emails",
        ],
        "correct": 1,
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
        "question": "A strong password should include:",
        "answers": [
          "Only lowercase letters",
          "Only your name and year",
          "A mix of letters, numbers, and symbols",
          "Your pet's name",
        ],
        "correct": 2,
      },
      {
        "question": "What does 'phishing' typically involve?",
        "answers": [
          "Physically stealing hardware",
          "Trying to trick users into giving personal information",
          "Flooding a server with traffic",
          "Deleting files from a server",
        ],
        "correct": 1,
      },
      {
        "question": "A firewall is:",
        "answers": [
          "A security system that monitors and controls incoming/outgoing traffic",
          "A type of coffee",
          "A large wall made of bricks",
          "A programming language",
        ],
        "correct": 0,
      },
      {
        "question":
            "Which of the following is a type of attack that makes a service unavailable?",
        "answers": [
          "Denial of Service (DoS)",
          "Phishing",
          "Brute Force",
          "Keylogging",
        ],
        "correct": 0,
      },
      {
        "question": "How can you verify a website’s authenticity?",
        "answers": [
          "Clicking any link you find",
          "Checking for HTTPS and valid certificates",
          "Ignoring browser warnings",
          "Trusting any URL with 'login' in it",
        ],
        "correct": 1,
      },
      {
        "question": "Multi-factor authentication (MFA) is:",
        "answers": [
          "Logging in only with a password",
          "Using two or more independent credentials to verify user identity",
          "Sharing your password with others",
          "Deleting your account",
        ],
        "correct": 1,
      },
      {
        "question": "Which is an example of physical security?",
        "answers": [
          "Firewall",
          "Antivirus",
          "Key card access to server room",
          "VPN",
        ],
        "correct": 2,
      },
      {
        "question": "What’s 'ransomware'?",
        "answers": [
          "A software update",
          "Malware that encrypts and demands payment to unlock files",
          "Open-source software",
          "Data recovery tool",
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
        "question":
            "Which language is primarily used for Android app development?",
        "answers": ["Swift", "Kotlin", "Ruby", "Go"],
        "correct": 1,
      },
      {
        "question": "What does IDE stand for?",
        "answers": [
          "Integrated Development Environment",
          "Internal Device Emulator",
          "Internet Data Engine",
          "Instant Download Extension",
        ],
        "correct": 0,
      },
      {
        "question": "Which of these is a version control system?",
        "answers": ["Git", "Django", "Firebase", "Xcode"],
        "correct": 0,
      },
      {
        "question": "What does an if statement do?",
        "answers": [
          "Creates a loop",
          "Performs a conditional check",
          "Defines a function",
          "Declares a variable",
        ],
        "correct": 1,
      },
      {
        "question": "Which keyword is used to create a class in Dart?",
        "answers": ["function", "struct", "class", "def"],
        "correct": 2,
      },
      {
        "question": "What does 'null safety' in Dart mean?",
        "answers": [
          "Absence of errors",
          "Prevention of null reference errors",
          "Security from hacking",
          "Faster compilation",
        ],
        "correct": 1,
      },
      {
        "question": "Which is NOT a data structure?",
        "answers": ["Stack", "Queue", "Algorithm", "Linked List"],
        "correct": 2,
      },
      {
        "question": "What does the operator '==' check for?",
        "answers": ["Assignment", "Subtraction", "Equality", "Division"],
        "correct": 2,
      },
      {
        "question": "What is the result of 10 % 3?",
        "answers": ["3", "1", "0", "10"],
        "correct": 1,
      },
    ];

    if (title == "UI/UX Designer") {
      print("UI/UX Loaded");
      return uiuxQuestions;
    } else if (title == "Data Analyst") {
      print("Data Loaded");
      return dataQuestions;
    } else if (title == "Cyber Security") {
      print("Cyber Loaded");
      return cyberQuestions;
    } else {
      print("Software Loaded");
      return defaultQuestions;
    }
  }

  @override
  void initState() {
    super.initState();
    print("JOB TITLE = ${widget.jobTitle}");

    questions = List<Map<String, dynamic>>.from(getQuestions(widget.jobTitle));
    questions.shuffle();
    selectedAnswers = List<int?>.filled(questions.length, null);

    // تجهيز المؤقت ليكون دقيقتين و30 ثانية (150 ثانية إجمالاً)
    _timerController = AnimationController(
      vsync: this,
      duration: const Duration(minutes: 2, seconds: 30),
    );

    // مراقبة المؤقت: بمجرد انتهاء الوقت (وصوله لـ صفر) يتم تسليم الامتحان تلقائياً
    _timerController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) {
        _handleTimeOut();
      }
    });
  }

  // تحويل الوقت المتبقي إلى نص بصيغة (دقيقة:ثانية) مثل 02:30
  String get timerString {
    Duration duration = _timerController.duration! * _timerController.value;
    return '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  // دالة التعامل مع انتهاء الوقت فجأة
  void _handleTimeOut() {
    if (!hasSubmitted) {
      // إظهار تنبيه للمستخدم بانتهاء الوقت ثم الحفظ
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text(
            "Time's Up!",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "The exam time has ended. Your score will be saved automatically.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // إغلاق التنبيه
                submitExam(); // استدعاء دالة حساب النتيجة ورفعها للفايربيز
              },
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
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

  void submitExam() async {
    // إيقاف المؤقت عند الضغط اليدوي على تسليم الامتحان
    _timerController.stop();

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
    await _saveResultToFirebase(correctAnswers);
  }

  void startExam() {
    setState(() {
      hasStarted = true;
    });
    // بدء العد التنازلي للمؤقت فور الضغط على زرار Start Exam
    _timerController.reverse(from: 1.0);
  }

  @override
  void dispose() {
    _timerController.dispose(); // تفريغ الذاكرة
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final purple = Colors.purple;
    final question = questions[currentQuestion];
    final answerCount = (question["answers"] as List).length;

    return PopScope(
      canPop: !(hasStarted && !hasSubmitted),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: purple,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: !(hasStarted && !hasSubmitted),
          title: Text(
            hasStarted && !hasSubmitted ? "Exam in Progress" : "Talent Go",
          ),
          // عرض ويدجت المؤقت التنازلي في الـ AppBar جهة اليمين بطريقة احترافية
          actions: [
            if (hasStarted && !hasSubmitted)
              AnimatedBuilder(
                animation: _timerController,
                builder: (context, child) {
                  return Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer, size: 18, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          timerString,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: !hasStarted
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10),
                      Text(
                        "Exam: ${widget.jobTitle ?? 'General'}",
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "Duration: 2:30 Minutes",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: startExam,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: purple,
                          minimumSize: const Size(180, 55),
                        ),
                        child: const Text(
                          'Start Exam',
                          style: TextStyle(fontSize: 20, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                )
              : hasSubmitted
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 96,
                        color: purple.shade400,
                      ),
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
                      const SizedBox(height: 40),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: purple,
                        ),
                        child: const Text(
                          "Go Back Home",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LinearProgressIndicator(
                      value: (currentQuestion + 1) / questions.length,
                      backgroundColor: purple.shade100,
                      color: purple,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Question ${currentQuestion + 1}/${questions.length}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: purple,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          question['question'],
                          style: const TextStyle(
                            fontSize: 19,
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
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: ElevatedButton(
                          onPressed: () => selectAnswer(index),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isSelected ? purple : Colors.white,
                            foregroundColor: isSelected ? Colors.white : purple,
                            side: BorderSide(color: purple),
                            minimumSize: const Size(double.infinity, 55),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              question['answers'][index],
                              style: const TextStyle(fontSize: 17),
                            ),
                          ),
                        ),
                      );
                    }),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: selectedAnswers[currentQuestion] != null
                          ? () => (currentQuestion == questions.length - 1)
                                ? submitExam()
                                : nextQuestion()
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        minimumSize: const Size(100, 55),
                      ),
                      child: Text(
                        currentQuestion == questions.length - 1
                            ? 'Submit Exam'
                            : 'Next Question',
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
