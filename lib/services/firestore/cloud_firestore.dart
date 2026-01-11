import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final CollectionReference users =
      FirebaseFirestore.instance.collection('users');

  // CREATE
  Future<void> addUser(String name, String email) {
    return users.add({
      'name': name,
      'email': email,
      'createdAt': Timestamp.now(),
    });
  }

  // READ
  Stream<QuerySnapshot> getUsers() {
    return users.orderBy('createdAt', descending: true).snapshots();
  }

  // UPDATE
  Future<void> updateUser(String id, String name, String email) {
    return users.doc(id).update({
      'name': name,
      'email': email,
    });
  }

  // DELETE
  Future<void> deleteUser(String id) {
    return users.doc(id).delete();
  }
}
