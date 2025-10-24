import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class SellerDashboard extends StatefulWidget {
  const SellerDashboard({super.key});

  @override
  State<SellerDashboard> createState() => _SellerDashboardState();
}

class _SellerDashboardState extends State<SellerDashboard> {
  final CollectionReference products =
  FirebaseFirestore.instance.collection('products');

  final ImagePicker _picker = ImagePicker();

  // 🧠 Function to show Add Product dialog
  void _addProductDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController priceController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    XFile? pickedImage;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          title: const Text("Add New Product"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                    controller: nameController,
                    decoration:
                    const InputDecoration(labelText: 'Product Name')),
                const SizedBox(height: 10),
                TextField(
                    controller: priceController,
                    decoration: const InputDecoration(labelText: 'Price'),
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true)),
                const SizedBox(height: 10),
                TextField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'Description')),
                const SizedBox(height: 10),

                // 📸 Image picker
                GestureDetector(
                  onTap: () async {
                    final image =
                    await _picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setState(() {
                        pickedImage = image;
                      });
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
                        ? Image.file(File(pickedImage!.path),
                        fit: BoxFit.cover)
                        : const Center(
                      child: Text("Tap to select image",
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

                // 🖼️ Step 2: Upload image to Firebase Storage
                final storageRef = FirebaseStorage.instance
                    .ref()
                    .child('products')
                    .child(productId)
                    .child('main.jpg');

                await storageRef.putFile(File(pickedImage!.path));

                final downloadUrl = await storageRef.getDownloadURL();

                // 🗃️ Step 3: Update Firestore doc with image URL
                await products.doc(productId).update({'image': downloadUrl});

                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text("✅ Product added successfully")));
              },
              child: const Text("Add"),
            ),
          ],
        );
      }),
    );
  }

  // 🗑️ Delete product + Storage folder
  Future<void> _deleteProduct(String productId) async {
    try {
      // Delete all files in folder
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
                  leading: product['image'] != null
                      ? Image.network(product['image'],
                      width: 60, height: 60, fit: BoxFit.cover)
                      : const Icon(Icons.image_not_supported),
                  title: Text(product['name']),
                  subtitle: Text("\$${product['price']}"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
