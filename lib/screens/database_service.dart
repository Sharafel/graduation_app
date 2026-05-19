import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> saveExamResult({
    required String userId,
    required String userName, // أضفنا اسم المستخدم هنا
    required String jobTitle, // غيرنا الاسم ليتوافق مع الـ Dashboard
    required int score,
  }) async {
    try {
      // استخدمنا .doc(userId) بدل .add() لمنع تكرار نفس المستخدم في القائمة
      await _db.collection('results').doc(userId).set(
        {
          'userId': userId,
          'name': userName, // الحقل متوافق مع الـ Dashboard
          'jobTitle': jobTitle, // الحقل متوافق مع الـ Dashboard
          'score': score,
          'submittedAt':
              FieldValue.serverTimestamp(), // الحقل متوافق مع الـ Dashboard
        },
        SetOptions(merge: true),
      ); // merge: true تضمن تحديث البيانات دون مسح الحقول الأخرى إن وجدت
    } catch (e) {
      throw Exception("The result was not saved: $e");
    }
  }
}
