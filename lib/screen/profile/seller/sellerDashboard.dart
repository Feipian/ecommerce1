import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
// import 'package:video_player/video_player.dart'; // 🎬 for preview (optional)

class SellerDashboard extends StatefulWidget {
  const SellerDashboard({super.key});

  @override
  State<SellerDashboard> createState() => _SellerDashboardState();
}

class _SellerDashboardState extends State<SellerDashboard> {
  final CollectionReference products =
  FirebaseFirestore.instance.collection('products');
  final ImagePicker _picker = ImagePicker();

  void _addProductDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController priceController = TextEditingController();
    final TextEditingController descController = TextEditingController();

    XFile? pickedImage;
    XFile? pickedVideo;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Add New Product"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Product Name')),
                  const SizedBox(height: 10),
                  TextField(
                    controller: priceController,
                    decoration: const InputDecoration(labelText: 'Price'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                      controller: descController,
                      decoration: const InputDecoration(labelText: 'Description')),
                  const SizedBox(height: 10),

                  // 📸 Image picker
                  GestureDetector(
                    onTap: () async {
                      final image = await _picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        setState(() => pickedImage = image);
                      }
                    },
                    child: Container(
                      height: 140,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: pickedImage != null
                          ? Image.file(File(pickedImage!.path), fit: BoxFit.cover)
                          : const Center(
                        child: Text("Tap to select product image",
                            style: TextStyle(color: Colors.grey)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 🎥 Video picker
                  GestureDetector(
                    onTap: () async {
                      final video = await _picker.pickVideo(source: ImageSource.gallery);
                      if (video != null) {
                        setState(() => pickedVideo = video);
                      }
                    },
                    child: Container(
                      height: 100,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: pickedVideo != null
                          ? const Center(
                        child: Text("🎬 Video selected",
                            style: TextStyle(color: Colors.green)),
                      )
                          : const Center(
                        child: Text("Tap to select product video (optional)",
                            style: TextStyle(color: Colors.grey)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel")),
              ElevatedButton(
                onPressed: () async {
                  if (nameController.text.isEmpty ||
                      priceController.text.isEmpty ||
                      pickedImage == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text("Please fill all fields and pick an image")));
                    return;
                  }

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text("Uploading product... Please wait")));

                  // 🧾 Step 1: Create product in Firestore
                  final docRef = await products.add({
                    'sellerId': FirebaseAuth.instance.currentUser!.uid,
                    'name': nameController.text,
                    'price': double.tryParse(priceController.text) ?? 0.0,
                    'description': descController.text,
                    'createdAt': FieldValue.serverTimestamp(),
                  });

                  final productId = docRef.id;

                  // 🖼️ Step 2: Upload image
                  final imageRef = FirebaseStorage.instance
                      .ref()
                      .child('products')
                      .child(productId)
                      .child('main.jpg');
                  await imageRef.putFile(File(pickedImage!.path));
                  final imageUrl = await imageRef.getDownloadURL();

                  String? videoUrl;
                  if (pickedVideo != null) {
                    // 🎥 Step 3: Upload video (optional)
                    final videoRef = FirebaseStorage.instance
                        .ref()
                        .child('products')
                        .child(productId)
                        .child('video.mp4');
                    await videoRef.putFile(File(pickedVideo!.path));
                    videoUrl = await videoRef.getDownloadURL();
                  }

                  // 🗃️ Step 4: Update Firestore doc with media URLs
                  await products.doc(productId).update({
                    'image': imageUrl,
                    if (videoUrl != null) 'videoUrl': videoUrl,
                  });

                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text("✅ Product added successfully")));
                },
                child: const Text("Add"),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _deleteProduct(String productId) async {
    try {
      final folderRef =
      FirebaseStorage.instance.ref().child('products').child(productId);
      final listResult = await folderRef.listAll();
      for (final item in listResult.items) {
        await item.delete();
      }

      await products.doc(productId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Product deleted successfully")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error deleting product: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Seller Dashboard"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addProductDialog,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: products.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text("No products yet"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final product = docs[index];
              final data = product.data() as Map<String, dynamic>;

              return Dismissible(
                key: ValueKey(product.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (_) async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Confirm Delete'),
                      content: const Text(
                          'Are you sure you want to delete this product?'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel')),
                        ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red),
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Delete')),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await _deleteProduct(product.id);
                    return true;
                  }
                  return false;
                },
                child: ListTile(
                  leading: data['image'] != null
                      ? Image.network(data['image'],
                      width: 60, height: 60, fit: BoxFit.cover)
                      : const Icon(Icons.image_not_supported),
                  title: Text(data['name']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("\$${data['price']}"),
                      if (data['video'] != null)
                        const Text("🎥 Video available",
                            style: TextStyle(fontSize: 12, color: Colors.green)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
