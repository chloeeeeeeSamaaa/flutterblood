import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/donor_model.dart';
import '../services/firestore_service.dart';
import '../services/cloudinary_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DonorProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DonorModel? _donor;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isUploadingPhoto = false;

  // ✅ Cached stream so watchDonor() always returns the same stream
  Stream<DonorModel?>? _donorStream;
  String? _watchedUserId;

  DonorModel? get donor => _donor;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isUploadingPhoto => _isUploadingPhoto;

  /// Returns a real-time stream AND keeps _donor in sync so
  /// context.watch<DonorProvider>().donor is always fresh.
  Stream<DonorModel?> watchDonor(String userId) {
    // Re-use the same stream if userId hasn't changed
    if (_watchedUserId == userId && _donorStream != null) {
      return _donorStream!;
    }

    _watchedUserId = userId;
    _donorStream = _db
        .collection('donors')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .snapshots()
        .map((snap) {
          if (snap.docs.isEmpty) {
            _donor = null;
            // Notify so widgets rebuild when donor is removed
            WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
            return null;
          }
          final doc = snap.docs.first;
          final donor = DonorModel.fromMap(doc.data(), doc.id);
          _donor = donor;
          // Notify listeners so context.watch() widgets rebuild immediately
          WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
          return donor;
        });

    return _donorStream!;
  }

  Future<void> loadDonor(String userId) async {
    _setLoading(true);
    try {
      _donor = await _firestoreService.getDonorByUserId(userId);
    } catch (e) {
      _errorMessage = e.toString();
    }
    _setLoading(false);
  }

  Future<bool> saveDonorProfile({
    required String userId,
    required String name,
    required String bloodType,
    required String location,
    required String contactNumber,
    XFile? imageFile,
  }) async {
    _setLoading(true);
    try {
      String? photoUrl;

      if (imageFile != null) {
        _isUploadingPhoto = true;
        notifyListeners();

        photoUrl = await CloudinaryService.uploadImage(imageFile);

        _isUploadingPhoto = false;
        notifyListeners();

        if (photoUrl == null) {
          _errorMessage =
              'Failed to upload photo. Check your connection and try again.';
          _setLoading(false);
          return false;
        }
      }

      if (_donor == null) {
        final newDonor = DonorModel(
          donorId: '',
          userId: userId,
          name: name,
          bloodType: bloodType,
          location: location,
          contactNumber: contactNumber,
          photoUrl: photoUrl,
          isAvailable: true,
          createdAt: DateTime.now(),
        );
        await _firestoreService.createDonor(newDonor);
      } else {
        final data = <String, dynamic>{
          'name': name,
          'bloodType': bloodType,
          'location': location,
          'contactNumber': contactNumber,
          if (photoUrl != null) 'photoUrl': photoUrl,
        };
        await _firestoreService.updateDonor(_donor!.donorId, data);
      }

      // ✅ The Firestore stream will automatically push the update,
      // but we also do a direct refresh so callers get it immediately.
      _donor = await _firestoreService.getDonorByUserId(userId);
      notifyListeners();

      _setLoading(false);
      return true;
    } catch (e) {
      _isUploadingPhoto = false;
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<void> toggleAvailability(String donorId, bool value) async {
    try {
      await _firestoreService.updateAvailability(donorId, value);
      _donor = _donor?.copyWith(isAvailable: value);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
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