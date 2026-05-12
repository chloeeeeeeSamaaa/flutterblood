import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/donor_model.dart';
import '../models/user_model.dart';
import '../models/blood_request_model.dart';
import '../models/notification_model.dart';
import '../utils/blood_type_compatibility.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── DONORS ──────────────────────────────────────────────────

  Future<void> saveDonor(DonorModel donor) async {
    await _db.collection('donors').doc(donor.donorId).set(donor.toMap());
  }

  Future<void> createDonor(DonorModel donor) async {
    final ref = _db.collection('donors').doc();
    final newDonor = DonorModel(
      donorId: ref.id,
      userId: donor.userId,
      name: donor.name,
      bloodType: donor.bloodType,
      location: donor.location,
      contactNumber: donor.contactNumber,
      photoUrl: donor.photoUrl,
      isAvailable: donor.isAvailable,
      createdAt: donor.createdAt,
    );
    await ref.set(newDonor.toMap());
  }

  Future<DonorModel?> getDonorByUserId(String userId) async {
    final query = await _db
        .collection('donors')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();
    if (query.docs.isEmpty) return null;
    return DonorModel.fromMap(query.docs.first.data(), query.docs.first.id);
  }

  Future<void> updateAvailability(String donorId, bool isAvailable) async {
    await _db.collection('donors').doc(donorId).update({
      'isAvailable': isAvailable,
    });
  }

  Future<void> updateDonor(String donorId, Map<String, dynamic> data) async {
    await _db.collection('donors').doc(donorId).update(data);
  }

  // ── BLOOD REQUESTS ──────────────────────────────────────────
Future<String> createBloodRequest(BloodRequestModel request) async {
  final ref = _db.collection('bloodRequests').doc();
  final data = {
    'requestId': ref.id,
    'requesterId': request.requesterId,
    'bloodTypeNeeded': request.bloodTypeNeeded,
    'location': request.location,
    'urgencyLevel': request.urgencyLevel,
    'additionalNotes': request.additionalNotes,
    'status': request.status,
    'createdAt': Timestamp.fromDate(request.createdAt),
    if (request.matchedDonorId != null)
      'matchedDonorId': request.matchedDonorId, // ✅
  };
  await ref.set(data);
  return ref.id;
}

  Stream<List<BloodRequestModel>> getRequesterRequests(String requesterId) {
    return _db
        .collection('bloodRequests')
        .where('requesterId', isEqualTo: requesterId)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((d) => BloodRequestModel.fromMap(d.data(), d.id))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Future<void> updateRequestStatus(
    String requestId,
    String status, {
    String? matchedDonorId,
  }) async {
    final data = <String, dynamic>{'status': status};
    if (matchedDonorId != null) data['matchedDonorId'] = matchedDonorId;
    await _db.collection('bloodRequests').doc(requestId).update(data);
  }

  // ✅ Simple delete — rules now allow it
  Future<void> deleteRequest(String requestId) async {
    await _db.collection('bloodRequests').doc(requestId).delete();
    debugPrint('✅ Deleted request: $requestId');
  }

  // ── MATCHING ────────────────────────────────────────────────

  Future<List<DonorModel>> findCompatibleDonors({
    required String bloodTypeNeeded,
    required String location,
  }) async {
    final compatibleTypes =
        BloodTypeCompatibility.getCompatibleDonors(bloodTypeNeeded);

    final query = await _db
        .collection('donors')
        .where('isAvailable', isEqualTo: true)
        .where('bloodType', whereIn: compatibleTypes)
        .get();

    return query.docs
        .map((d) => DonorModel.fromMap(d.data(), d.id))
        .where((d) => d.location.toLowerCase() == location.toLowerCase())
        .toList();
  }

  // ── INCOMING REQUESTS FOR DONOR ─────────────────────────────

Stream<List<BloodRequestModel>> getIncomingRequestsForDonor(
    String donorBloodType, {String? donorId}) {
  return _db
      .collection('bloodRequests')
      .where('status', isEqualTo: 'Pending')
      .snapshots()
      .map((snap) {
        final list = snap.docs
            .map((d) => BloodRequestModel.fromMap(d.data(), d.id))
            .where((r) {
              // ✅ Show if compatible blood type OR directly targeted at this donor
              final compatible = BloodTypeCompatibility
                  .getCompatibleDonors(r.bloodTypeNeeded);
              final isCompatible = compatible.contains(donorBloodType);
              final isDirected = donorId != null &&
                  r.matchedDonorId == donorId;
              return isCompatible || isDirected;
            })
            .toList();
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      });
}
// ── DONATION HISTORY ────────────────────────────────────────
// Show both Matched and Fulfilled so donor sees accepted requests
Stream<List<BloodRequestModel>> getDonationHistory(String donorId) {
  return _db
      .collection('bloodRequests')
      .where('matchedDonorId', isEqualTo: donorId)
      .snapshots()
      .map((snap) {
        final list = snap.docs
            .map((d) => BloodRequestModel.fromMap(d.data(), d.id))
            .where((r) =>
                r.status == 'Matched' || r.status == 'Fulfilled')
            .toList();
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      });
}

// Also fix donation count to include Matched
Stream<int> getDonationCount(String donorId) {
  return _db
      .collection('bloodRequests')
      .where('matchedDonorId', isEqualTo: donorId)
      .snapshots()
      .map((snap) => snap.docs
          .where((d) =>
              d.data()['status'] == 'Matched' ||
              d.data()['status'] == 'Fulfilled')
          .length);
}

  // ── NOTIFICATIONS ───────────────────────────────────────────

  Future<void> createNotification(NotificationModel notification) async {
    final ref = _db.collection('notifications').doc();
    await ref.set({
      ...notification.toMap(),
      'notificationId': ref.id,
    });
  }

  Stream<List<NotificationModel>> getNotifications(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((d) => NotificationModel.fromMap(d.data(), d.id))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _db
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }
Future<UserModel?> getUserById(String uid) async {
  final doc = await _db.collection('users').doc(uid).get();
  if (!doc.exists || doc.data() == null) return null;
  return UserModel.fromMap(doc.data()!);
}
  Future<DonorModel?> getDonorById(String donorId) async {
    final doc = await _db.collection('donors').doc(donorId).get();
    if (!doc.exists || doc.data() == null) return null;
    return DonorModel.fromMap(doc.data()!, doc.id);
  }
  Future<void> deleteNotification(String notificationId) async {
  await _db.collection('notifications').doc(notificationId).delete();
  debugPrint('✅ Deleted notification: $notificationId');
}
// ✅ Add this to FirestoreService
Future<void> updateUserPhoto(String uid, String photoUrl) async {
  await _db.collection('users').doc(uid).update({'photoUrl': photoUrl});
}
Future<void> updateUserField(String uid, String field, String value) async {
  await _db.collection('users').doc(uid).update({field: value});
}
}