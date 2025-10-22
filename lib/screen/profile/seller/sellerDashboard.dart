// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
//
// class SellerDashboard extends StatefulWidget {
//   const SellerDashboard({super.key});
//
//   @override
//   State<SellerDashboard> createState() => _SellerDashboardState();
// }
//
// class _SellerDashboardState extends State<SellerDashboard> {
//   final CollectionReference products =
//   FirebaseFirestore.instance.collection('products');
//
//   void _addProductDialog() {
//     final TextEditingController nameController = TextEditingController();
//     final TextEditingController priceController = TextEditingController();
//     final TextEditingController imageController = TextEditingController();
//     final TextEditingController descController = TextEditingController();
//
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Add New Product"),
//         content: SingleChildScrollView(
//           child: Column(
//             children: [
//               TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Product Name')),
//               TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Price')),
//               TextField(controller: imageController, decoration: const InputDecoration(labelText: 'Image URL')),
//               TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
//           ElevatedButton(
//             onPressed: () async {
//               await products.add({
//                 'sellerId': FirebaseAuth.instance.currentUser!.uid,
//                 'name': nameController.text,
//                 'price': double.tryParse(priceController.text) ?? 0.0,
//                 'image': imageController.text,
//                 'description': descController.text,
//                 'createdAt': FieldValue.serverTimestamp(),
//               });
//               Navigator.pop(context);
//             },
//             child: const Text("Add"),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Seller Dashboard"),
//         centerTitle: true,
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _addProductDialog,
//         child: const Icon(Icons.add),
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: products.orderBy('createdAt', descending: true).snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//           final docs = snapshot.data!.docs;
//           if (docs.isEmpty) return const Center(child: Text("No products yet"));
//
//
//           return ListView.builder(
//             itemCount: docs.length,
//             itemBuilder: (context, index) {
//               final product = docs[index];
//
//               return Dismissible(
//                   key: ValueKey(product.id),
//                   direction: DismissDirection.endToStart,
//                   background: Container(
//                     color: Colors.red,
//                     alignment: Alignment.centerRight,
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//
//                   ),
//                   confirmDismiss: (_) async {
//                     final confirm = await showDialog<bool>(
//                       context: context,
//                       builder: (context) => AlertDialog(
//                         title: const Text('Confirm Delete'),
//                         content: const Text('Are you sure you want to delete this product?'),
//                         actions: [
//                           TextButton(
//                             onPressed: () => Navigator.pop(context, false),
//                             child: const Text('Cancel'),
//                           ),
//                           ElevatedButton(
//                             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//                             onPressed: () => Navigator.pop(context, true),
//                             child: const Text('Delete'),
//                           ),
//                         ],
//                       ),
//                     );
//
//                     if (confirm == true) {
//                       await FirebaseFirestore.instance
//                           .collection('products')
//                           .doc(product.id)
//                           .delete();
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(content: Text("Product deleted")),
//                       );
//                       return true;
//                     }
//                     return false;
//                   },child:
//               ListTile(
//                 leading: Image.network(product['image'], width: 60, height: 60, fit: BoxFit.cover),
//                 title: Text(product['name']),
//                 subtitle: Text("\$${product['price']}"),
//                 trailing: IconButton(
//                   icon: const Icon(Icons.delete_outline, color: Colors.red),
//                   onPressed: () async {
//                     await products.doc(product.id).delete();
//                   },
//                 ),
//               ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
