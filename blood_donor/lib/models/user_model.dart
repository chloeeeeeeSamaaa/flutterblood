import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String? photoUrl;
  final String? phone;      // ✅ added
  final String? location;   // ✅ added
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
    this.phone,             // ✅ optional
    this.location,          // ✅ optional
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? '',
      photoUrl: map['photoUrl'] as String?,
      phone: map['phone'] as String?,       // ✅ added
      location: map['location'] as String?, // ✅ added
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'name': name,
    'email': email,
    'role': role,
    if (photoUrl != null) 'photoUrl': photoUrl,
    if (phone != null) 'phone': phone,       // ✅ only written if set
    if (location != null) 'location': location, // ✅ only written if set
    'createdAt': Timestamp.fromDate(createdAt),
  };
}