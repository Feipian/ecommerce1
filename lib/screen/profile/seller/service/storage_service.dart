// import 'dart:typed_data';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
// import 'package:flutter/foundation.dart';
//
// class StorageService {
//   final FirebaseStorage _storage = FirebaseStorage.instance;
//
//   /// Uploads a video file (bytes) to Firebase Storage
//   /// and returns its download URL.
//   Future<String> uploadVideo({
//     required String productId,
//     required Uint8List videoBytes,
//     required String fileName,
//   }) async {
//     try {
//       // Reference path: videos/{productId}/{filename}
//       final ref = _storage.ref().child('videos/$productId/$fileName');
//
//       // Upload file
//       final uploadTask = ref.putData(videoBytes);
//
//       // Wait for completion
//       final snapshot = await uploadTask.whenComplete(() => null);
//
//       // Get download URL
//       final downloadUrl = await snapshot.ref.getDownloadURL();
//
//       return downloadUrl;
//     } catch (e, st) {
//       debugPrint("❌ Error uploading video: $e\n$st");
//       rethrow;
//     }
//   }
//
//   /// Upload an image (if you need this later)
//   Future<String> uploadImage({
//     required String productId,
//     required Uint8List imageBytes,
//     required String fileName,
//   }) async {
//     try {
//       final ref = _storage.ref().child('images/$productId/$fileName');
//       final uploadTask = ref.putData(imageBytes);
//       final snapshot = await uploadTask.whenComplete(() => null);
//       final downloadUrl = await snapshot.ref.getDownloadURL();
//       return downloadUrl;
//     } catch (e, st) {
//       debugPrint("❌ Error uploading image: $e\n$st");
//       rethrow;
//     }
//   }
//
//   /// Uploads raw bytes (Uint8List) to Firebase Storage under folder/fileName.
//   /// Returns the download URL.
//   Future<String> uploadWebFile({
//     required Uint8List fileBytes,
//     required String fileName,
//     required String folder,
//     required productId,
//   }) async {
//
//     try {
//       // should includ product id in folder name
//       final path = '$folder/$productId/$fileName';
//       final ref = _storage.ref().child(path);
//
//       final metadata = firebase_storage.SettableMetadata(
//         contentType: _guessContentType(fileName),
//       );
//
//       final uploadTask = ref.putData(fileBytes, metadata);
//       final snapshot = await uploadTask.whenComplete(() => null);
//       final downloadUrl = await snapshot.ref.getDownloadURL();
//       return downloadUrl;
//     } catch (e, st) {
//       debugPrint('StorageService.uploadWebFile error: $e\n$st');
//       rethrow;
//     }
//   }
//
//
//   /// A tiny helper to guess the content-type from file extension.
//   /// Not perfect but good enough for typical images/videos.
//   String _guessContentType(String fileName) {
//     final lower = fileName.toLowerCase();
//     if (lower.endsWith('.png')) return 'image/png';
//     if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
//     if (lower.endsWith('.gif')) return 'image/gif';
//     if (lower.endsWith('.webp')) return 'image/webp';
//     if (lower.endsWith('.mp4')) return 'video/mp4';
//     if (lower.endsWith('.mov')) return 'video/quicktime';
//     if (lower.endsWith('.avi')) return 'video/x-msvideo';
//     // fallback
//     return 'application/octet-stream';
//   }
// }
