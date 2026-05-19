import 'package:flutter/material.dart';
import 'exam_page.dart';
import 'package:firebase_auth/firebase_auth.dart';

class JobDetailsPage extends StatelessWidget {
  final String jobTitle;
  final String userName;

  const JobDetailsPage({
    super.key,
    required this.jobTitle,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: Text(
          jobTitle,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.purple[700],
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(), // توزيع مرن للعناصر في الشاشة
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(
                    color: Colors.purple.withOpacity(0.1),
                    width: 1,
                  ),
                ),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.business_center_rounded,
                          size: 48,
                          color: Colors.purple[700],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        jobTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple[900],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Welcome, $userName!\nPrepare yourself for the qualification exam designed specifically for this role.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // زرار بدء الامتحان العصري والمريح للضغط
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple[700],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                  shadowColor: Colors.purple.withOpacity(0.3),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ExamPage(
                        jobTitle: jobTitle.trim(),
                        userName: userName,
                      ),
                    ),
                  );
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Start Exam",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.play_arrow_rounded, size: 22),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

// ---- HomePage المطور بكروت عصرية وانسيابية ----
class HomePage extends StatelessWidget {
  HomePage({super.key});

  final List<Map<String, dynamic>> jobs = [
    {'title': 'Software Developer', 'icon': Icons.code_rounded},
    {'title': 'UI/UX Designer', 'icon': Icons.design_services_rounded},
    {'title': 'Data Analyst', 'icon': Icons.analytics_rounded},
    {'title': 'Cyber Security', 'icon': Icons.security_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB), // خلفية ناعمة تبرز بياض الكروت
      appBar: AppBar(
        title: const Text(
          'Talent Go',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.purple[700],
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available Jobs',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple[900],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Select a track to start your evaluation',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // الحسابات الذكية بتاعتك للحفاظ على تناسق الارتفاع بدون سكرول
                final double totalAvailableHeight = constraints.maxHeight;
                final int itemCount = jobs.length;
                const double separatorHeight =
                    12; // زيادة المسافة شوية لراحة العين
                final double totalSeparatorHeight =
                    (itemCount - 1) * separatorHeight;
                final double itemHeight =
                    (totalAvailableHeight - totalSeparatorHeight - 32) /
                    itemCount;

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: jobs.length,
                  separatorBuilder: (context, index) =>
                      SizedBox(height: separatorHeight),
                  itemBuilder: (context, index) {
                    return SizedBox(
                      height: itemHeight,
                      width: double.infinity,
                      child: Card(
                        elevation: 0, // إلغاء الـ Shadow التقليدي الحاد
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: Colors.purple.withOpacity(
                              0.08,
                            ), // تحديد خفيف وأنيق للكارت
                            width: 1,
                          ),
                        ),
                        color: Colors.white,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(
                            16,
                          ), // تأثير ضغط دائري ناعم
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => JobDetailsPage(
                                  jobTitle: jobs[index]['title'],
                                  userName:
                                      FirebaseAuth
                                          .instance
                                          .currentUser
                                          ?.displayName ??
                                      "User",
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                // أيقونة الوظيفة داخل حاوية دائرية ناعمة
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Colors.purple.shade50,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    jobs[index]['icon'],
                                    color: Colors.purple[700],
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // اسم الوظيفة
                                Expanded(
                                  child: Text(
                                    jobs[index]['title'],
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                                // سهم الانتقال اللطيف
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16,
                                  color: Colors.purple[300],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
