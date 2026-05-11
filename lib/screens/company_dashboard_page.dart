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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Company Dashboard'),
        backgroundColor: Colors.purple,
      ),
      body: Column(
        children: [
          // SEARCH + FILTER
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search by name',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val.toLowerCase();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _selectedJobCategory,
                  items: jobCategories
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedJobCategory = val!;
                    });
                  },
                ),
              ],
            ),
          ),

          // DATA STREAM
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('exam_results')
                  .orderBy('submittedAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                // FILTER
                final filtered = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  final name = (data['name'] ?? '').toString().toLowerCase();
                  final job = (data['jobTitle'] ?? '').toString();

                  final matchSearch = name.contains(_searchQuery);
                  final matchJob = _selectedJobCategory == 'All'
                      ? true
                      : job == _selectedJobCategory;

                  return matchSearch && matchJob;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text("No Results Found"));
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final data = filtered[index].data() as Map<String, dynamic>;

                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.purple,
                          child: Text("${index + 1}"),
                        ),
                        title: Text(data['name'] ?? 'No Name'),
                        subtitle: Text(data['jobTitle'] ?? 'No Job'),
                        trailing: Text(
                          "Score: ${data['score'] ?? 0}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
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
