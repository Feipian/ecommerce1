// import 'dart:async';
// import 'dart:html' as html; // for file upload on web
// import 'dart:typed_data';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:ecommerce/screen/profile/seller/service/product_service.dart';
// import 'package:ecommerce/screen/profile/seller/service/storage_service.dart';
// import 'package:flutter/material.dart';
//
//
//
//
// class SellerDashboardWeb extends StatefulWidget {
//   const SellerDashboardWeb({super.key});
//
//   @override
//   State<SellerDashboardWeb> createState() => _SellerDashboardWebState();
// }
//
// class _SellerDashboardWebState extends State<SellerDashboardWeb> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _priceController = TextEditingController();
//   final _descController = TextEditingController();
//   // Add a controller for image URL
//   final _imageUrlController = TextEditingController();
//
//
//   html.File? _imageFile;
//   html.File? _videoFile;
//   Uint8List? _videoBytes;
//
//   // final productService = ProductService();
//
//   final products = FirebaseFirestore.instance.collection('products');
//   // final storageService = StorageService();
//
//   // Pick an image with validation
//   void _pickImage() {
//     final uploadInput = html.FileUploadInputElement()..accept = 'image/*';
//     uploadInput.click();
//
//     uploadInput.onChange.listen((event) {
//       final file = uploadInput.files?.first;
//       if (file != null) {
//         // Validate file size (max 5MB)
//         if (file.size > 5 * 1024 * 1024) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Image file too large. Please choose a file under 5MB.'),
//               backgroundColor: Colors.red,
//             ),
//           );
//           return;
//         }
//
//         setState(() {
//           _imageFile = file;
//         });
//       }
//     });
//   }
//
//   // Pick a video with validation
//   void _pickVideo() {
//     final uploadInput = html.FileUploadInputElement()..accept = 'video/*';
//     uploadInput.click();
//
//     uploadInput.onChange.listen((event) {
//       final file = uploadInput.files?.first;
//       if (file != null) {
//         // Validate file size (max 50MB for videos)
//         if (file.size > 50 * 1024 * 1024) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Video file too large. Please choose a file under 50MB.'),
//               backgroundColor: Colors.red,
//             ),
//           );
//           return;
//         }
//
//         final reader = html.FileReader();
//         reader.readAsArrayBuffer(file);
//         reader.onLoadEnd.listen((event) {
//           setState(() {
//             _videoFile = file;
//             _videoBytes = reader.result as Uint8List;
//           });
//         });
//       }
//     });
//   }
//
//   Future<Uint8List> _readFileAsBytes(html.File file) async {
//     final reader = html.FileReader();
//     final completer = Completer<Uint8List>();
//
//     reader.readAsArrayBuffer(file);
//
//     reader.onLoadEnd.listen((_) {
//       completer.complete(reader.result as Uint8List);
//     });
//
//     reader.onError.listen((_) {
//       completer.completeError("Error reading file: ${reader.error}");
//     });
//
//     return completer.future;
//   }
//
//   bool _isSubmitting = false;
//   String? _uploadProgress;
//
//   // Submit product with validation, loading states, and error handling
//   Future<void> _submitProduct() async {
//     if (_isSubmitting) return; // Prevent double submission
//
//     // Validate form
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => _isSubmitting = true);
//
//     try {
//       String? imageUrl = _imageUrlController.text.trim();
//       String? videoUrl;
//
//       // Show progress indicator
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Uploading product...')),
//         );
//       }
//
//       // 0️⃣ Create a new document reference for the product
//       final newProductRef = FirebaseFirestore.instance.collection('products').doc();
//
//       // 1️⃣ Get the auto-generated productId
//       final productId = newProductRef.id;
//
//       // 1️⃣ Upload image if file was picked
//       if (imageUrl.isEmpty && _imageFile != null) {
//         setState(() => _uploadProgress = 'Uploading image...');
//         final imageUint8List = await _readFileAsBytes(_imageFile!);
//         // imageUrl = await storageService.uploadWebFile(
//         //   fileBytes: imageUint8List,
//         //   fileName: _imageFile!.name,
//         //   folder: "product_images",
//         //   productId: productId,
//         // );
//       }
//
//       // 2️⃣ Upload video if picked
//       if (_videoFile != null) {
//         setState(() => _uploadProgress = 'Uploading video...');
//         final videoBytes = await _readFileAsBytes(_videoFile!);
//
//         // Upload video to storage
//         // videoUrl = await storageService.uploadWebFile(
//         //   fileBytes: videoBytes,
//         //   fileName: _videoFile!.name,
//         //   folder: "product_videos",
//         //   productId: productId,
//         // );
//       }
//
//       // 3️⃣ Create product in Firestore
//       setState(() => _uploadProgress = 'Saving product...');
//       // await productService.uploadProduct(
//       //   context: context,
//       //   name: _nameController.text.trim(),
//       //   price: _priceController.text.trim(),
//       //   image: imageUrl ?? _imageUrlController.text.trim(),
//       //   description: _descController.text.trim(),
//       //
//       //   videoUrl: videoUrl,
//       // );
//
//       // 4️⃣ Clear form and show success
//       _clearForm();
//
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Product uploaded successfully!'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       }
//
//     } catch (e) {
//       print('Error uploading product: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Error: ${e.toString()}'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isSubmitting = false);
//       }
//     }
//   }
//
//   void _clearForm() {
//     _nameController.clear();
//     _priceController.clear();
//     _descController.clear();
//     _imageUrlController.clear();
//     setState(() {
//       _imageFile = null;
//       _videoFile = null;
//       _videoBytes = null;
//       _uploadProgress = null;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Seller Dashboard (Web)"),
//         centerTitle: true,
//       ),
//       body: Center(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(maxWidth: 600),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   const Text(
//                     "Upload Your Product",
//                     style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 24),
//
//                   // Product name
//                   TextFormField(
//                     controller: _nameController,
//                     decoration: const InputDecoration(
//                       labelText: "Product Name",
//                       border: OutlineInputBorder(),
//                     ),
//                     validator: (value) =>
//                     value!.isEmpty ? "Enter product name" : null,
//                   ),
//                   const SizedBox(height: 16),
//
//                   // Price
//                   TextFormField(
//                     controller: _priceController,
//                     decoration: const InputDecoration(
//                       labelText: "Price",
//                       border: OutlineInputBorder(),
//                     ),
//                     keyboardType: TextInputType.number,
//                     validator: (value) =>
//                     value!.isEmpty ? "Enter price" : null,
//                   ),
//                   const SizedBox(height: 16),
//
//                   // Description
//                   TextFormField(
//                     controller: _descController,
//                     decoration: const InputDecoration(
//                       labelText: "Description",
//                       border: OutlineInputBorder(),
//                     ),
//                     maxLines: 3,
//                   ),
//                   const SizedBox(height: 16),
//
//
//                   // 1️⃣ Text field for image URL
//                   TextFormField(
//                     controller: _imageUrlController,
//                     decoration: const InputDecoration(
//                       labelText: "Image URL (or leave empty to upload)",
//                       border: OutlineInputBorder(),
//                     ),
//                     onChanged: (_) {
//                       setState(() {
//                         _imageFile = null; // clear picked file if user types URL
//                       });
//                     },
//                   ),
//                   const SizedBox(height: 12),
//
//                   // Image upload
//                   OutlinedButton.icon(
//                     icon: const Icon(Icons.image),
//                     label: Text(_imageFile == null
//                         ? "Upload Product Image"
//                         : "Image Selected: ${_imageFile!.name}"),
//                     onPressed: _pickImage,
//                   ),
//                   const SizedBox(height: 16),
//
//                   // Video upload
//                   OutlinedButton.icon(
//                     icon: const Icon(Icons.video_call),
//                     label: Text(_videoFile == null
//                         ? "Upload Introduction Video (optional)"
//                         : "Video Selected: ${_videoFile!.name}"),
//                     onPressed: _pickVideo,
//                   ),
//                   const SizedBox(height: 24),
//
//                   // Progress indicator
//                   if (_uploadProgress != null) ...[
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.blue.shade50,
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: Colors.blue.shade200),
//                       ),
//                       child: Row(
//                         children: [
//                           const SizedBox(
//                             width: 16,
//                             height: 16,
//                             child: CircularProgressIndicator(strokeWidth: 2),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Text(
//                               _uploadProgress!,
//                               style: TextStyle(
//                                 color: Colors.blue.shade700,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                   ],
//
//                   // Submit button
//                   ElevatedButton.icon(
//                     icon: _isSubmitting
//                         ? const SizedBox(
//                             width: 16,
//                             height: 16,
//                             child: CircularProgressIndicator(strokeWidth: 2),
//                           )
//                         : const Icon(Icons.cloud_upload),
//                     label: Text(_isSubmitting ? "Uploading..." : "Submit Product"),
//                     onPressed: _isSubmitting ? null : _submitProduct,
//                     style: ElevatedButton.styleFrom(
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
