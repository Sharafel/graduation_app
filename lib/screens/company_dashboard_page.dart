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
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.purple, width: 2),
          ),
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Company Dashboard',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.purple[700],
          elevation: 4,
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
                          .collection('results')
                          .orderBy('score', descending: true)
                          .orderBy('submittedAt', descending: true)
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
                                fontSize: 20,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }

                        // Filtering and searching
                        List<QueryDocumentSnapshot> filteredDocs = snapshot
                            .data!
                            .docs
                            .where((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              final name = (data['name'] ?? '')
                                  .toString()
                                  .toLowerCase();
                              final jobTitle = (data['jobTitle'] ?? '')
                                  .toString();
                              final matchSearch = name.contains(_searchQuery);
                              final matchCategory =
                                  _selectedJobCategory == 'All' ||
                                  jobTitle == _selectedJobCategory;
                              return matchSearch && matchCategory;
                            })
                            .toList();

                        if (filteredDocs.isEmpty) {
                          return const Center(
                            child: Text(
                              'No exam results yet',
                              style: TextStyle(
                                fontSize: 20,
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
                            final name = data['name'] ?? 'No Name';
                            final jobTitle = data['jobTitle'] ?? 'Unknown';
                            final score = data['score'] ?? 0;
                            final submittedAt =
                                (data['submittedAt'] as Timestamp?)?.toDate();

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

// Separate widget for modern result card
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

  Color get _rankBadgeColor {
    switch (rank) {
      case 1:
        return Colors.deepPurple.shade800;
      case 2:
        return Colors.deepPurple.shade400;
      case 3:
        return Colors.deepPurple.shade200;
      default:
        return Colors.purple.shade50;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = submittedAt != null
        ? "${submittedAt!.day.toString().padLeft(2, '0')}/${submittedAt!.month.toString().padLeft(2, '0')}/${submittedAt!.year} (${submittedAt!.hour.toString().padLeft(2, '0')}:${submittedAt!.minute.toString().padLeft(2, '0')})"
        : 'Unknown';
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        child: Row(
          children: [
            // Rank Badge
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _rankBadgeColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.15),
                    offset: const Offset(2, 4),
                    blurRadius: 6,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                '$rank',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black12,
                      blurRadius: 2,
                      offset: Offset(1, 2),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 24),
            // Info Block
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.purple[900],
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.work_outline,
                        color: Colors.purple.shade400,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          jobTitle,
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: Colors.purple[700],
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            // Score and Date block
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Icon(Icons.grade, color: Colors.amber[700], size: 22),
                    const SizedBox(width: 4),
                    Text(
                      "$score",
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: Colors.purple[200],
                    ),
                    const SizedBox(width: 3),
                    Text(
                      dateStr,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
