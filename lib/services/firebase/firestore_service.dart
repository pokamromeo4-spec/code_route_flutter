import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:code_route_flutter/models/test_question.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Questions
  Future<void> uploadQuestion(TestQuestion question) async {
    await _db.collection('questions').doc(question.id.toString()).set(question.toMap());
  }

  Future<void> seedQuestions(List<TestQuestion> questions) async {
    WriteBatch batch = _db.batch();
    int count = 0;
    for (var q in questions) {
      var docRef = _db.collection('questions').doc(q.id.toString());
      batch.set(docRef, q.toMap());
      count++;
      if (count == 500) {
        await batch.commit();
        batch = _db.batch();
        count = 0;
      }
    }
    if (count > 0) await batch.commit();
  }

  Stream<List<TestQuestion>> getQuestions() {
    return _db.collection('questions').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => TestQuestion.fromMap(doc.data())).toList());
  }

  Future<List<TestQuestion>> getQuestionsByTheme(String themeId) async {
    var snapshot = await _db
        .collection('questions')
        .where('themeId', isEqualTo: themeId)
        .get();
    return snapshot.docs.map((doc) => TestQuestion.fromMap(doc.data())).toList();
  }

  // User Profile
  Future<void> createUserProfile(String uid, Map<String, dynamic> profileData) async {
    await _db.collection('users').doc(uid).set(profileData, SetOptions(merge: true));
  }

  Future<DocumentSnapshot> getUserProfile(String uid) async {
    return await _db.collection('users').doc(uid).get();
  }

  Future<void> updateXp(String uid, int xpToAdd) async {
    await _db.collection('users').doc(uid).update({
      'xp': FieldValue.increment(xpToAdd),
    });
  }
}
