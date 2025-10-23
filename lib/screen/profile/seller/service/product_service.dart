// import 'dart:typed_data';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'storage_service.dart'; // <-- your upload helper
//
// class ProductService {
//   final _products = FirebaseFirestore.instance.collection('products');
//   final _storage = StorageService();
//
//   /// Uploads product info (and optional video) to Firestore + Storage.
//   Future<void> uploadProduct({
//     required BuildContext context,
//     required String name,
//     required String price,
//     required String image,
//     required String description,
//     String? videoUrl,
//     Uint8List? videoBytes, // New parameter for pre-uploaded video URL
//   }) async {
//     try {
//       // 1️⃣ Create product ID
//       final newProductRef = _products.doc();
//       final productId = newProductRef.id;
//
//       // 2️⃣ Handle video upload
//       String? finalVideoUrl = videoUrl; // Use pre-uploaded URL if available
//
//       // for mobile/desktop
//       if (videoBytes != null && videoUrl == null) {
//         finalVideoUrl = await _storage.uploadVideo(
//           productId: productId,
//           videoBytes: videoBytes,
//           fileName: 'intro_video.mp4',
//         );
//       }
//
//       // 3️⃣ Add Firestore document
//       await newProductRef.set({
//         'sellerId': FirebaseAuth.instance.currentUser!.uid,
//         'name': name,
//         'price': double.tryParse(price) ?? 0.0,
//         'image': image, // thumbnail or image URL
//         'description': description,
//         'videoUrl': finalVideoUrl,
//         'createdAt': FieldValue.serverTimestamp(),
//       });
//
//       // 4️⃣ Confirm to user
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('✅ Product uploaded successfully!')),
//       );
//     } catch (e, st) {
//       debugPrint('❌ Error uploading product: $e\n$st');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error uploading product: $e')),
//       );
//     }
//   }
// }
