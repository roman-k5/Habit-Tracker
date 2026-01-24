import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/habit.dart';

class HabitService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  CollectionReference get _habitsCollection {
    if (_userId == null) {
      throw Exception("User must be logged in to access habits");
    }
    return _firestore.collection('users').doc(_userId).collection('habits');
  }

  // Read Habits (Stream for real-time updates)
  Stream<List<Habit>> getHabits() {
    if (_userId == null) return Stream.value([]);
    
    return _habitsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        
        // Ensure ID matches document ID if needed, or strictly follow stored data
        if (data['id'] == null) {
           data['id'] = doc.id;
        }
        return Habit.fromJson(data);
      }).toList();
    });
  }

  // Add Habit
  Future<void> addHabit(Habit habit) async {
    // We can use the habit.id as the document ID
    await _habitsCollection.doc(habit.id).set(habit.toJson());
  }

  // Update Habit
  Future<void> updateHabit(Habit habit) async {
    await _habitsCollection.doc(habit.id).set(habit.toJson(), SetOptions(merge: true));
  }

  // Delete Habit
  Future<void> deleteHabit(String id) async {
    await _habitsCollection.doc(id).delete();
  }
}
