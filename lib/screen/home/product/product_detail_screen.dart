// File: product_detail_screen.dart

import 'package:flutter/material.dart';
// Import the video player widget you created
import 'product_video_player.dart';

class ProductDetailScreen extends StatelessWidget {
  final String productId;
  final Map<String, dynamic> productData;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    required this.productData,
  });

  // Helper getters for media URLs and checks
  String get _imageUrl => productData['image'] ?? '';
  String get _videoUrl => productData['videoUrl'] ?? '';

  bool get _hasVideo => (productData['videoUrl'] is String) && productData['videoUrl'].isNotEmpty;
  bool get _hasImage => (productData['image'] is String) && productData['image'].isNotEmpty;


  @override
  Widget build(BuildContext context) {
    // Determine which tabs to show based on available media
    final List<String> tabs = [];
    if (_hasVideo) tabs.add('video');
    if (_hasImage) tabs.add('Image');

    // Default to 1 tab if no media is found, just to avoid an error
    int tabCount = tabs.isEmpty ? 1 : tabs.length;

    // Use DefaultTabController to provide tab state to the TabBar and TabBarView
    return DefaultTabController(
      length: tabCount,
      child: Scaffold(
        appBar: AppBar(
          title: Text(productData['name'] ?? 'Product Detail'),
          // Only show TabBar if there is more than one media item
          bottom: tabCount > 1 ? TabBar(
            tabs: tabs.map((title) => Tab(text: title)).toList(),
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            indicatorSize: TabBarIndicatorSize.label,
          ) : null, // Hide the tab bar if only one item or none is present
        ),

        // The body contains scrollable content
        body: ListView(
          children: <Widget>[
            // 1. Media Section (Tabbed View)
            _buildMediaSectionTabbed(context, tabs),

            // 2. Product Info Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Product Name
                  Text(
                    productData['name'] ?? 'Product Name',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8.0),
                  // Price
                  Text(
                    '\$${productData['price']?.toStringAsFixed(2) ?? '0.00'}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.green),
                  ),
                  const SizedBox(height: 16.0),
                  // Description
                  Text(
                    productData['description'] ?? 'A detailed description of the product will go here. It highlights the features and benefits, and any technical specifications.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const Divider(height: 32.0),
                  // Additional details
                  Text('Product ID: $productId', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),

        // 3. Action Button Section (Sticky Bottom Bar)
        bottomNavigationBar: _buildBottomBar(context),
      ),
    );
  }

  // Helper widget for the TabBarView media section
  Widget _buildMediaSectionTabbed(BuildContext context, List<String> tabs) {
    List<Widget> mediaViews = [];

    // Add Video Player
    if (_hasVideo) {
      mediaViews.add(ProductVideoPlayer(videoUrl: _videoUrl));
    }

    // Add Image Display
    if (_hasImage) {
      mediaViews.add(
        SizedBox(
          width: double.infinity,
          height: 250, // Fixed height for a consistent media section size
          child: Image.network(
            _imageUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(child: CircularProgressIndicator());
            },
            errorBuilder: (context, error, stackTrace) => const Center(
              child: Icon(Icons.broken_image, size: 100, color: Colors.grey),
            ),
          ),
        ),
      );
    }

    if (mediaViews.isEmpty) {
      // Fallback placeholder if neither image nor video is provided
      return const SizedBox(
        height: 250,
        child: Center(child: Text('No media available for this product.')),
      );
    }

    // Use a SizedBox to give the TabBarView a specific height within the ListView
    return SizedBox(
      height: 250,
      child: TabBarView(
        children: mediaViews,
      ),
    );
  }


  // Helper widget for the sticky bottom action bar
  Widget _buildBottomBar(BuildContext context) {
    // Account for safe area padding (e.g., notches/gesture bars)
    final safeAreaBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(16.0, 8.0, 16.0, safeAreaBottom + 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: Colors.grey.shade300, width: 0.5)),
      ),
      child: ElevatedButton(
        onPressed: () {
          // Handle Add to Cart / Buy Now logic
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${productData['name'] ?? 'Product'} added to cart!')),
          );
        },
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50), // Full width button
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