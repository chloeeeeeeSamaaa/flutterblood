import 'package:cloud_firestore/cloud_firestore.dart';

class DonorModel {
  final String donorId;
  final String userId;
  final String name;
  final String bloodType;
  final String location;
  final String contactNumber;
  final String? photoUrl;
  final bool isAvailable;
  final DateTime createdAt;

  DonorModel({
    required this.donorId,
    required this.userId,
    required this.name,
    required this.bloodType,
    required this.location,
    required this.contactNumber,
    this.photoUrl,
    required this.isAvailable,
    required this.createdAt,
  });

  factory DonorModel.fromMap(Map<String, dynamic> map, String id) {
    return DonorModel(
      donorId: id,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      bloodType: map['bloodType'] ?? '',
      location: map['location'] ?? '',
      contactNumber: map['contactNumber'] ?? '',
      photoUrl: map['photoUrl'] as String?,
      isAvailable: map['isAvailable'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'name': name,
    'bloodType': bloodType,
    'location': location,
    'contactNumber': contactNumber,
    if (photoUrl != null) 'photoUrl': photoUrl, // ✅ only write if set
    'isAvailable': isAvailable,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  // ✅ Full copyWith — every field is individually overridable
  DonorModel copyWith({
    String? donorId,
    String? userId,
    String? name,
    String? bloodType,
    String? location,
    String? contactNumber,
    String? photoUrl,
    bool? isAvailable,
    DateTime? createdAt,
  }) {
    return DonorModel(
      donorId: donorId ?? this.donorId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      bloodType: bloodType ?? this.bloodType,
      location: location ?? this.location,
      contactNumber: contactNumber ?? this.contactNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}