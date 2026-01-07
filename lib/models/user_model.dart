 import 'package:flutter/foundation.dart';

class User {
  final String docId;
  final String name;
  final String age;
  final String dob;

  User({
    required this.docId,
    required this.name,
    required this.age,
    required this.dob,
  });

  factory User.fromJson(String id, Map<String, dynamic> json) {
    return User(
      docId: id,
      name: json['name']?.toString() ?? '',
      age: json['age']?.toString() ?? '',
      dob: json['dob']?.toString() ?? '',
    );
  }
}
