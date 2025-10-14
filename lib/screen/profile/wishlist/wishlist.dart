import 'package:flutter/material.dart';
import 'wishlist_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlistService = WishlistService();

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("My Wishlist"),
        centerTitle: true,
        backgroundColor: Colors.grey.shade100,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: wishlistService.wishlistStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final wishlist = snapshot.data?.docs ?? [];

          if (wishlist.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text("No items in your wishlist yet",
                      style: TextStyle(color: Colors.black54, fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: wishlist.length,
            itemBuilder: (context, index) {
              final doc = wishlist[index];
              final item = doc.data() as Map<String, dynamic>;
              final productId = doc.id;

              return Dismissible(
                key: Key(productId),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.redAccent,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (direction) async {
                  return await showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text("Remove from Wishlist?"),
                      content: Text("Are you sure you want to remove ${item['name']}?"),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text("Cancel"),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text("Remove"),
                        ),
                      ],
                    ),
                  );
                },
                onDismissed: (_) async {
                  await wishlistService.removeFromWishlist(productId);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("${item['name']} removed from wishlist")),
                  );
                },
                child: ListTile(
                  leading: Image.network(item['image'], width: 60, height: 60, fit: BoxFit.cover),
                  title: Text(item['name']),
                  subtitle: Text("\$${item['price']}"),
                  trailing: const Icon(Icons.favorite, color: Colors.red),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
