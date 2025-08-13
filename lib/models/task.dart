import 'package:cloud_firestore/cloud_firestore.dart';

class Task {
  final String id;
  final String text;
  final DateTime date;
  final bool completed;
  final String projectId;
  final String userId;

  Task({
    required this.id,
    required this.text,
    required this.date,
    required this.completed,
    required this.projectId,
    required this.userId,
  });

  factory Task.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    return Task(
      id: snapshot.id,
      text: data?['text'],
      date: (data?['date'] as Timestamp).toDate(),
      completed: data?['completed'],
      projectId: data?['projectId'],
      userId: data?['userId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'text': text,
      'date': Timestamp.fromDate(date),
      'completed': completed,
      'projectId': projectId,
      'userId': userId,
    };
  }
}
