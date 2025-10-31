// File: product_detail_screen.dart

import 'package:flutter/material.dart';
// NOTE: You'll also need 'firebase_storage' and 'dots_indicator' packages
// for a complete solution based on your storage method.
import 'product_video_player.dart'; // Assume this file is present

// --- 1. Full-Screen Image Viewer Component ---
class ImageViewerScreen extends StatelessWidget {
  final String imageUrl;

  const ImageViewerScreen({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark background for better contrast
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        title: const Text('Zoom View', style: TextStyle(color: Colors.white)),
      ),
      body: Center(
        // InteractiveViewer enables pinch-to-zoom and panning
        child: InteractiveViewer(
          boundaryMargin: const EdgeInsets.all(20.0),
          minScale: 0.5,
          maxScale: 4.0,
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain, // Ensure the whole image fits the screen initially
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            },
            errorBuilder: (context, error, stackTrace) => const Center(
              child: Icon(Icons.broken_image, size: 100, color: Colors.grey),
            ),
          ),
        ),
      ),
    );
  }
}

// --- 2. Product Detail Screen Component ---
class ProductDetailScreen extends StatefulWidget {
  final String productId;
  final Map<String, dynamic> productData;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    required this.productData,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  String get _imageUrl => widget.productData['image'] ?? '';
  String get _videoUrl => widget.productData['videoUrl'] ?? '';

  bool get _hasVideo => (_videoUrl is String) && _videoUrl.isNotEmpty;
  bool get _hasImage => (_imageUrl is String) && _imageUrl.isNotEmpty;

  // List of media items with type and URL
  late List<Map<String, String>> _mediaList;

  @override
  void initState() {
    super.initState();

    _mediaList = [];
    if (_hasVideo) {
      _mediaList.add({'type': 'video', 'url': _videoUrl});
    }
    if (_hasImage) {
      _mediaList.add({'type': 'image', 'url': _imageUrl});
    }

    _pageController.addListener(() {
      if (_pageController.page != null) {
        setState(() {
          _currentPage = _pageController.page!.round();
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productData['name'] ?? 'Product Detail'),
      ),

      body: ListView(
        children: <Widget>[
          // 1. Media Section (Gallery/Carousel View)
          _buildMediaGallery(context),

          // 2. Product Info Section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  widget.productData['name'] ?? 'Product Name',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8.0),
                Text(
                  '\$${widget.productData['price']?.toStringAsFixed(2) ?? '0.00'}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.green),
                ),
                const SizedBox(height: 16.0),
                Text(
                  widget.productData['description'] ?? 'A detailed description of the product will go here. It highlights the features and benefits, and any technical specifications.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const Divider(height: 32.0),
                Text('Product ID: ${widget.productId}', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),

      // 3. Action Button Section (Sticky Bottom Bar)
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  // Helper widget for the Gallery/Carousel media section
  Widget _buildMediaGallery(BuildContext context) {
    if (_mediaList.isEmpty) {
      return const SizedBox(
        height: 250,
        child: Center(child: Text('No media available for this product.')),
      );
    }

    return Stack(
      children: [
        // PageView: Allows swiping between media items
        SizedBox(
          height: 250,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _mediaList.length,
            itemBuilder: (context, index) {
              final media = _mediaList[index];

              if (media['type'] == 'video') {
                return ProductVideoPlayer(videoUrl: media['url']!);
              } else {
                // Image Display with Tap Handler for Zoom
                return GestureDetector(
                  onTap: () {
                    // Navigate to the zoomable viewer screen on tap
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) => ImageViewerScreen(imageUrl: media['url']!),
                      ),
                    );
                  },
                  child: Container(
                    color: Colors.black, // Background color for 'contain' fit
                    child: Image.network(
                      media['url']!,
                      fit: BoxFit.contain, // Ensures entire image is visible
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator(color: Colors.white));
                      },
                      errorBuilder: (context, error, stackTrace) => const Center(
                        child: Icon(Icons.broken_image, size: 100, color: Colors.grey),
                      ),
                    ),
                  ),
                );
              }
            },
          ),
        ),

        // Dot Indicators (Overlayed at the bottom center)
        if (_mediaList.length > 1)
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_mediaList.length, (index) {
                return Container(
                  width: 8.0,
                  height: 8.0,
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentPage == index
                          ? Colors.white
                          : Colors.white.withOpacity(0.5),
                      border: Border.all(color: Colors.black, width: 0.5)
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }


  // Helper widget for the sticky bottom action bar
  Widget _buildBottomBar(BuildContext context) {
    final safeAreaBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(16.0, 8.0, 16.0, safeAreaBottom + 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: Colors.grey.shade300, width: 0.5)),
      ),
      child: ElevatedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${widget.productData['name'] ?? 'Product'} added to cart!')),
          );
        },
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text(
          'Add to Cart',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}