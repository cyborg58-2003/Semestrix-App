import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/subject.dart';
import '../models/quiz.dart';
import '../models/assignment.dart';
import '../models/task.dart';
import '../models/timetable.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String userId;

  FirestoreService(this.userId);

  Future<void> initializeUserData(String name) async {
    await _db.collection('users').doc(userId).set({
      'uid': userId,
      'name': name,
      'createdAt': Timestamp.now(),
    });
  }

  // Timetable operations
  Stream<List<TimeSlot>> getTimetable() {
    return _db
        .collection('users')
        .doc(userId)
        .collection('timetable')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TimeSlot.fromMap(doc.data()))
            .toList());
  }

  Future<void> addTimeSlot(TimeSlot slot) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('timetable')
        .doc(slot.id)
        .set(slot.toMap());
  }

  Future<void> updateTimeSlot(TimeSlot slot) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('timetable')
        .doc(slot.id)
        .update(slot.toMap());
  }

  Future<void> deleteTimeSlot(String id) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('timetable')
        .doc(id)
        .delete();
  }

  // Subject operations
  Stream<List<Subject>> getSubjects() {
    return _db
        .collection('users')
        .doc(userId)
        .collection('subjects')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Subject.fromMap(doc.data()))
            .toList());
  }

  Future<void> addSubject(Subject subject) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('subjects')
        .doc(subject.id)
        .set(subject.toMap());
  }

  Future<void> updateSubject(Subject subject) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('subjects')
        .doc(subject.id)
        .update(subject.toMap());
  }

  Future<void> deleteSubject(String id) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('subjects')
        .doc(id)
        .delete();
  }

  // Quiz operations
  Stream<List<Quiz>> getQuizzes() {
    return _db
        .collection('users')
        .doc(userId)
        .collection('quizzes')
        .orderBy('deadline')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Quiz.fromMap(doc.data()))
            .toList());
  }

  Future<void> addQuiz(Quiz quiz) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('quizzes')
        .doc(quiz.id)
        .set(quiz.toMap());
  }

  Future<void> updateQuiz(Quiz quiz) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('quizzes')
        .doc(quiz.id)
        .update(quiz.toMap());
  }

  Future<void> deleteQuiz(String id) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('quizzes')
        .doc(id)
        .delete();
  }

  // Assignment operations
  Stream<List<Assignment>> getAssignments() {
    return _db
        .collection('users')
        .doc(userId)
        .collection('assignments')
        .orderBy('deadline')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Assignment.fromMap(doc.data()))
            .toList());
  }

  Future<void> addAssignment(Assignment assignment) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('assignments')
        .doc(assignment.id)
        .set(assignment.toMap());
  }

  Future<void> updateAssignment(Assignment assignment) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('assignments')
        .doc(assignment.id)
        .update(assignment.toMap());
  }

  Future<void> deleteAssignment(String id) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('assignments')
        .doc(id)
        .delete();
  }

  // Task operations
  Stream<List<Task>> getTasks() {
    return _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Task.fromMap(doc.data()))
            .toList());
  }

  Future<void> addTask(Task task) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .doc(task.id)
        .set(task.toMap());
  }

  Future<void> updateTask(Task task) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .doc(task.id)
        .update(task.toMap());
  }

  Future<void> deleteTask(String id) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .doc(id)
        .delete();
  }
}