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

  factory User.fromJson(String docId, Map<String, dynamic> json) {
    return User(
      docId: docId,
      name: json['name'] ?? '',
      age: (json['age'] ?? 0) is int
          ? json['age']
          : int.tryParse(json['age'].toString()) ?? 0,
      dob: json['dob'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'dob': dob,
    };
  }
}

