import 'package:flutter/material.dart';
import '../models/blood_request_model.dart';
import '../models/notification_model.dart';
import '../services/firestore_service.dart';

class RequestProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

 Future<bool> submitRequest({
  required String requesterId,
  required String bloodTypeNeeded,
  required String location,
  required String urgencyLevel,
  required String additionalNotes,
  String? directDonorId,
}) async {
  _setLoading(true);
  try {
    final request = BloodRequestModel(
      requestId: '',
      requesterId: requesterId,
      bloodTypeNeeded: bloodTypeNeeded,
      location: location,
      urgencyLevel: urgencyLevel,
      additionalNotes: additionalNotes,
      status: 'Pending', // ✅ always Pending — donor must accept
      matchedDonorId: directDonorId, // ✅ still store donor so incoming filter works
      createdAt: DateTime.now(),
    );

    await _service.createBloodRequest(request);

    // Notify compatible donors or the specific donor
    if (directDonorId == null) {
      final donors = await _service.findCompatibleDonors(
        bloodTypeNeeded: bloodTypeNeeded,
        location: location,
      );
      for (final donor in donors) {
        await _service.createNotification(NotificationModel(
          notificationId: '',
          userId: donor.userId,
          title: 'New Blood Request 🩸',
          message:
              'A $bloodTypeNeeded blood request is needed in $location.',
          isRead: false,
          createdAt: DateTime.now(),
        ));
      }
    }
    // ✅ Direct donor gets notified in search_donors_screen already

    _setLoading(false);
    return true;
  } catch (e) {
    _errorMessage = e.toString();
    _setLoading(false);
    return false;
  }
}

  Future<bool> cancelRequest(String requestId) async {
    try {
      await _service.updateRequestStatus(requestId, 'Cancelled');
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> fulfillRequest(String requestId) async {
    try {
      await _service.updateRequestStatus(requestId, 'Fulfilled');
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

Future<bool> deleteRequest(String requestId) async {
  try {
    await _service.deleteRequest(requestId);
    return true;
  } catch (e) {
    _errorMessage = e.toString();
    debugPrint('❌ Delete error: $e');
    notifyListeners();
    return false;
  }
}

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}