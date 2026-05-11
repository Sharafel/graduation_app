import 'package:flutter/material.dart';
import 'exam_page.dart';
import 'company_dashboard_page.dart';

// JobDetailsPage Widget with Start Exam button
class JobDetailsPage extends StatelessWidget {
  final String jobTitle;

  const JobDetailsPage({super.key, required this.jobTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(jobTitle), backgroundColor: Colors.purple),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Text(
                "Details about $jobTitle",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: () {
                // Ensure we consistently pass the jobTitle to ExamPage
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ExamPage(jobTitle: jobTitle, userName: 'Sharaf'),
                  ),
                );
              },
              child: const Text("Start Exam"),
            ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  HomePage({super.key});

  // IMPORTANT: Ensure the job title used here EXACTLY matches the expected string in ExamPage logic!
  // If ExamPage expects e.g. 'Cyber Security' without space, use that.
  // If there is an issue where "Cyber Security" doesn't show exam, fix the string to match ExamPage.
  final List<Map<String, dynamic>> jobs = [
    {'title': 'Software Developer', 'icon': Icons.code},
    {'title': 'UI/UX Designer', 'icon': Icons.design_services},
    {'title': 'Data Analyst', 'icon': Icons.analytics},
    // Make sure this spelling matches what ExamPage expects!
    {'title': 'Cyber Security', 'icon': Icons.security},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Talent Go'),
        backgroundColor: Colors.purple,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Text(
              'Available Jobs',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 18),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CompanyDashboardPage(),
                    ),
                  );
                },
                child: const Text(
                  "Company Dashboard",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ),

          const SizedBox(height: 15),

          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double totalAvailableHeight = constraints.maxHeight;
                final int itemCount = jobs.length;
                const double separatorHeight = 10;
                final double totalSeparatorHeight =
                    (itemCount - 1) * separatorHeight;
                final double itemHeight =
                    (totalAvailableHeight - totalSeparatorHeight) / itemCount;

                return ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: jobs.length,
                  itemBuilder: (context, index) {
                    return SizedBox(
                      height: itemHeight,
                      width: double.infinity,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: Colors.purple.shade50,
                          child: Icon(
                            jobs[index]['icon'],
                            color: Colors.purple,
                          ),
                        ),
                        title: Text(jobs[index]['title']),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => JobDetailsPage(
                                jobTitle: jobs[index]['title'],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
