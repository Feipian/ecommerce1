import 'package:ecommerce/screen/home/product/product_detail_screen.dart';
import 'package:ecommerce/screen/profile/wishlist/wishlist_service.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  void _showVideoPreview(BuildContext context, String videoUrl) {
    final videoController = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
    final chewieController = ChewieController(
      videoPlayerController: videoController,
      autoPlay: true,
      looping: true,
    );

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(10),
        child: AspectRatio(
          aspectRatio: 9 / 16,
          child: Stack(
            children: [
              Chewie(controller: chewieController),
              Positioned(
                top: 16,
                right: 16,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () {
                    videoController.dispose();
                    chewieController.dispose();
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wishlistService = WishlistService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Products"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snapshot.data?.docs ?? [];
          if (products.isEmpty) {
            return const Center(child: Text("No products available"));
          }

          final screenWidth = MediaQuery.of(context).size.width;
          int crossAxisCount = 2;
          if (screenWidth > 900) crossAxisCount = 4;
          else if (screenWidth > 600) crossAxisCount = 3;

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.65,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final productDoc = products[index];
              final productId = productDoc.id;
              final data = productDoc.data() as Map<String, dynamic>;
              final videoUrl = data['videoUrl'];

              return StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(wishlistService.uid)
                    .collection('wishlist')
                    .doc(productId)
                    .snapshots(),
                builder: (context, wishSnapshot) {
                  final isInWishlist = wishSnapshot.data?.exists ?? false;

                  return GestureDetector(
                    onTap: () {
                      // Navigate to product detail page (optional)
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductDetailScreen(
                            productId: productId,
                            productData: data, // Passing the entire data map
                          ),
                        ),
                      );
                    },
                    onLongPress: () {
                      if (videoUrl != null && videoUrl.isNotEmpty) {
                        _showVideoPreview(context, videoUrl);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('No video available')),
                        );
                      }
                    },
                    child: Card(
                      elevation: 3,
                      shadowColor: Colors.black26,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                              child: data['image'] != null
                                  ? Image.network(
                                data['image'],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image, size: 80, color: Colors.grey),
                              )
                                  : const Icon(Icons.image_not_supported, size: 80, color: Colors.grey),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['name'] ?? 'Unnamed',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "\$${data['price']?.toStringAsFixed(2) ?? '0.00'}",
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: IconButton(
                              icon: Icon(
                                isInWishlist ? Icons.favorite : Icons.favorite_border,
                                color: isInWishlist ? Colors.red : Colors.grey,
                              ),
                              onPressed: () async {
                                if (isInWishlist) {
                                  await wishlistService.removeFromWishlist(productId);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Removed from wishlist')),
                                  );
                                } else {
                                  await wishlistService.addWishlistItem(productId, {
                                    'productId': productId,
                                    'name': data['name'],
                                    'price': data['price'],
                                    'image': data['image'],
                                    'createdAt': FieldValue.serverTimestamp(),
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Added to wishlist')),
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
