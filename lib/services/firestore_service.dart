import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/task.dart';

class FirestoreService extends ChangeNotifier {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser!.uid;

  Stream<List<Task>> getTasksStream(DateTime selectedDate) {
    return _firestore
        .collection('tasks')
        .where('userId', isEqualTo: _userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(selectedDate.copyWith(hour: 0, minute: 0, second: 0, millisecond: 0)))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(selectedDate.copyWith(hour: 23, minute: 59, second: 59, millisecond: 999)))
        .withConverter(
          fromFirestore: Task.fromFirestore,
          toFirestore: (task, _) => task.toFirestore(),
        )
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Future<void> addTask(Task task) async {
    await _firestore.collection('tasks').add(task.toFirestore());
  }

  Future<void> updateTask(Task task) async {
    await _firestore.collection('tasks').doc(task.id).update(task.toFirestore());
  }

  Future<void> deleteTask(String taskId) async {
    await _firestore.collection('tasks').doc(taskId).delete();
  }
}
