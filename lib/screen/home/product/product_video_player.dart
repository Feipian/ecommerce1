// File: product_video_player.dart

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class ProductVideoPlayer extends StatefulWidget {
  final String videoUrl;

  const ProductVideoPlayer({super.key, required this.videoUrl});

  @override
  State<ProductVideoPlayer> createState() => _ProductVideoPlayerState();
}

class _ProductVideoPlayerState extends State<ProductVideoPlayer> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  void _initializePlayer() async {
    // 1. Initialize VideoPlayerController from a network URL
    _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));

    try {
      await _videoPlayerController.initialize();

      // 2. Initialize ChewieController for controls and UI
      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: false, // Don't auto-play immediately
        looping: true, // Typically, product videos loop
        aspectRatio: _videoPlayerController.value.aspectRatio,
        allowFullScreen: true,
        showOptions: false,

      );
    } catch (e) {
      // In a real app, you'd log this error
      print('Error initializing video player: $e');
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    // IMPORTANT: Dispose of controllers when the widget is removed
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // Handle initialization error
    if (_chewieController == null || !_videoPlayerController.value.isInitialized) {
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.videocam_off, size: 40, color: Colors.grey),
              SizedBox(height: 8),
              Text('Video not available.', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    // Display the video player
    return AspectRatio(
      aspectRatio: _chewieController!.aspectRatio ?? 16 / 9,
      child: Chewie(
        controller: _chewieController!,
      ),
    );
  }
}