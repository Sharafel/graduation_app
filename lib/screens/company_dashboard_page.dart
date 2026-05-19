import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CompanyDashboardPage extends StatefulWidget {
  const CompanyDashboardPage({Key? key}) : super(key: key);

  @override
  State<CompanyDashboardPage> createState() => _CompanyDashboardPageState();
}

class _CompanyDashboardPageState extends State<CompanyDashboardPage> {
  String _searchQuery = '';
  String _selectedJobCategory = 'All';

  static const List<String> jobCategories = [
    'All',
    'Software Developer',
    'UI/UX Designer',
    'Data Analyst',
    'Cyber Security',
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        primarySwatch: Colors.purple,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
        scaffoldBackgroundColor: const Color(
          0xFFF9FAFB,
        ), // خلفية ناعمة جداً تبرز جمال الكروت
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.purple.withOpacity(0.03),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.purple.withOpacity(0.1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.purple.withOpacity(0.15)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.purple, width: 2),
          ),
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Company Dashboard',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: Colors.purple[700],
          elevation: 0, // جعل الهيدر مسطح وأنيق
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Search Bar & Filter
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Search
                      Expanded(
                        flex: 5,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: TextField(
                            decoration: const InputDecoration(
                              hintText: 'Search by user name',
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.purple,
                              ),
                            ),
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val.trim().toLowerCase();
                              });
                            },
                          ),
                        ),
                      ),
                      // Dropdown
                      Expanded(
                        flex: 4,
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'Filter by job title',
                            prefixIcon: Icon(
                              Icons.filter_list,
                              color: Colors.purple,
                            ),
                          ),
                          value: _selectedJobCategory,
                          items: jobCategories
                              .map(
                                (cat) => DropdownMenuItem<String>(
                                  value: cat,
                                  child: Text(cat),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedJobCategory = val;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Results List
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('exam_results')
                          .orderBy('score', descending: true)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Colors.purple,
                            ),
                          );
                        }

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Center(
                            child: Text(
                              'No exam results yet',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }

                        // Filtering and searching
                        List<QueryDocumentSnapshot>
                        filteredDocs = snapshot.data!.docs.where((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final name =
                              (data['userName'] ??
                                      '') // تم التعديل ليطابق التغيير الحقيقي عندك
                                  .toString()
                                  .toLowerCase();
                          final jobTitle = (data['jobTitle'] ?? '').toString();
                          final matchSearch = name.contains(_searchQuery);
                          final matchCategory =
                              _selectedJobCategory == 'All' ||
                              jobTitle == _selectedJobCategory;
                          return matchSearch && matchCategory;
                        }).toList();

                        if (filteredDocs.isEmpty) {
                          return const Center(
                            child: Text(
                              'No matching exam results',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.only(bottom: 24),
                          itemCount: filteredDocs.length,
                          itemBuilder: (context, idx) {
                            final doc = filteredDocs[idx];
                            final data = doc.data() as Map<String, dynamic>;
                            final jobTitle = data['jobTitle'] ?? 'Unknown';
                            final name = data['userName'] ?? 'No Name';
                            final score = data['score'] ?? 0;
                            final submittedAt = (data['date'] as Timestamp?)
                                ?.toDate();

                            // Rank: index+1
                            return _ExamResultCard(
                              rank: idx + 1,
                              name: name,
                              jobTitle: jobTitle,
                              score: score,
                              submittedAt: submittedAt,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// الكارت المطور باحترافية وبشكل ديناميكي كامل
class _ExamResultCard extends StatelessWidget {
  final int rank;
  final String name;
  final String jobTitle;
  final int score;
  final DateTime? submittedAt;

  const _ExamResultCard({
    required this.rank,
    required this.name,
    required this.jobTitle,
    required this.score,
    required this.submittedAt,
    Key? key,
  }) : super(key: key);

  // تلوين ذكي وفخم للمراكز الثلاثة الأولى (لوحة شرف)
  Color get _rankBadgeColor {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700); // ذهبي ملكي للمركز الأول
      case 2:
        return const Color(0xFFC0C0C0); // فضي أنيق للمركز الثاني
      case 3:
        return const Color(0xFFCD7F32); // برونزي للمركز الثالث
      default:
        return Colors.purple.shade50; // موف فاتح لباقي المراكز
    }
  }

  Color get _rankTextColor {
    return rank <= 3 ? Colors.black87 : Colors.purple.shade800;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = submittedAt != null
        ? "${submittedAt!.day.toString().padLeft(2, '0')}/${submittedAt!.month.toString().padLeft(2, '0')}/${submittedAt!.year}"
        : 'Unknown';

    return Card(
      elevation: 0, // إلغاء الـ Shadow التقليدي الحاد
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Colors.purple.withOpacity(0.08),
          width: 1,
        ), // تحديد خفيف للكارت
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Row(
          children: [
            // Rank Badge المطور دائري وانسيابي
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _rankBadgeColor,
                shape: BoxShape.circle, // شكل دائري مريح للعين
              ),
              alignment: Alignment.center,
              child: Text(
                '$rank',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _rankTextColor,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Info Block
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.work_outline_rounded,
                        color: Colors.grey.shade500,
                        size: 15,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          jobTitle,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            // Score and Date block (مُرتب ومنسق داخل كبسولة Chip)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50, // خلفية خضراء هادئة للدرجة
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: Colors.amber[700],
                        size: 18,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        "$score",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  dateStr,
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
