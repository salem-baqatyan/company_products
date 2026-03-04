import 'package:company_products/screens/const/shared_function.dart';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:screenshot/screenshot.dart';

class ImageZoomScreen extends StatelessWidget {
  final String imageUrl;
  const ImageZoomScreen({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final ScreenshotController screenshotController = ScreenshotController();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.share, size: 40),
        backgroundColor: Colors.transparent,
        onPressed: () async {
          await SharedFunction.generateScreenshot(screenshotController);
        },
      ),
      body: Center(
        child: Screenshot(
          controller: screenshotController,
          child: PhotoView(
            imageProvider: CachedNetworkImageProvider(imageUrl),
            backgroundDecoration: const BoxDecoration(color: Colors.black),
            minScale: PhotoViewComputedScale.contained,
            maxScale: PhotoViewComputedScale.covered * 2.0,
          ),
        ),
      ),
    );
  }
}
