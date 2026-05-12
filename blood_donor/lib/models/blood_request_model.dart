import 'package:cloud_firestore/cloud_firestore.dart';

class BloodRequestModel {
  final String requestId;
  final String requesterId;
  final String bloodTypeNeeded;
  final String location;
  final String urgencyLevel; // 'Normal' or 'Urgent'
  final String additionalNotes;
  final String status; // 'Pending', 'Matched', 'Fulfilled', 'Cancelled'
  final String? matchedDonorId;
  final DateTime createdAt;

  BloodRequestModel({
    required this.requestId,
    required this.requesterId,
    required this.bloodTypeNeeded,
    required this.location,
    required this.urgencyLevel,
    required this.additionalNotes,
    required this.status,
    this.matchedDonorId,
    required this.createdAt,
  });

  factory BloodRequestModel.fromMap(Map<String, dynamic> map, String id) {
    return BloodRequestModel(
      requestId: id,
      requesterId: map['requesterId'] ?? '',
      bloodTypeNeeded: map['bloodTypeNeeded'] ?? '',
      location: map['location'] ?? '',
      urgencyLevel: map['urgencyLevel'] ?? 'Normal',
      additionalNotes: map['additionalNotes'] ?? '',
      status: map['status'] ?? 'Pending',
      matchedDonorId: map['matchedDonorId'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'requesterId': requesterId,
    'bloodTypeNeeded': bloodTypeNeeded,
    'location': location,
    'urgencyLevel': urgencyLevel,
    'additionalNotes': additionalNotes,
    'status': status,
    'matchedDonorId': matchedDonorId,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}