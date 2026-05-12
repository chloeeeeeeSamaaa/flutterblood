import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  // ✅ Replace these with your actual Cloudinary credentials
static const String _cloudName = 'dixt3rcel';
static const String _uploadPreset = 'bloodtzy'; // ✅ your unsigned preset
static const String _folder = 'rare_blood_donors';

  static const String _uploadUrl =
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload';

  /// Compress + upload image to Cloudinary, returns secure URL
  static Future<String?> uploadImage(XFile imageFile) async {
    try {
      // ── Compress first ───────────────────────────────────
      final bytes = await imageFile.readAsBytes();
      final compressed = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: 400,
        minHeight: 400,
        quality: 75,
        format: CompressFormat.jpeg,
      );

      debugPrint(
          '📦 Original: ${bytes.length ~/ 1024}KB → Compressed: ${compressed.length ~/ 1024}KB');

      // ── Upload to Cloudinary ─────────────────────────────
      final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl));

      request.fields['upload_preset'] = _uploadPreset;
      request.fields['folder'] = _folder;

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          compressed,
          filename:
              'donor_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ),
      );

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final json = jsonDecode(responseBody);
        final secureUrl = json['secure_url'] as String;
        debugPrint('✅ Uploaded to Cloudinary: $secureUrl');
        return secureUrl;
      } else {
        debugPrint('❌ Cloudinary error: $responseBody');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Upload failed: $e');
      return null;
    }
  }
}