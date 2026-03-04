import 'dart:typed_data';
import 'dart:io';

import 'package:company_products/image_adjust_provider.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class ImagePreviewScreen extends StatefulWidget {
  final Uint8List imageBytes;

  const ImagePreviewScreen({super.key, required this.imageBytes});

  @override
  State<ImagePreviewScreen> createState() => _ImagePreviewScreenState();
}

class _ImagePreviewScreenState extends State<ImagePreviewScreen> {
  late img.Image currentImage;
  late ImageAdjustProvider adjustProvider;

  @override
  void initState() {
    super.initState();
    currentImage = img.decodeImage(widget.imageBytes)!;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    adjustProvider = Provider.of<ImageAdjustProvider>(context, listen: false);

    // تطبيق الإعدادات المحفوظة
    setState(() {
      if (adjustProvider.rotationAngle != 0) {
        currentImage = img.copyRotate(
          currentImage,
          angle: adjustProvider.rotationAngle,
        );
      }

      if (adjustProvider.isFlipped) {
        currentImage = img.flipHorizontal(currentImage);
      }
    });
  }

  void _rotate() {
    setState(() {
      currentImage = img.copyRotate(currentImage, angle: 180);
      adjustProvider.setRotationAngle(
        (adjustProvider.rotationAngle + 180) % 360,
      );
    });
  }

  void _flip() {
    setState(() {
      currentImage = img.flipHorizontal(currentImage);
      adjustProvider.setFlipped(!adjustProvider.isFlipped);
    });
  }

  Future<void> _share() async {
    final Uint8List finalImage = Uint8List.fromList(
      img.encodePng(currentImage),
    );
    final directory = await getTemporaryDirectory();
    final filePath = '${directory.path}/detail_image.png';
    final file = File(filePath);
    await file.writeAsBytes(finalImage);

    final xFile = XFile(filePath);
    await Share.shareXFiles([xFile], text: 'مواصفات الجوال');
  }

  @override
  Widget build(BuildContext context) {
    final Uint8List displayBytes = Uint8List.fromList(
      img.encodePng(currentImage),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('معاينة الصورة'),
        actions: [
          IconButton(
            onPressed: () {
              adjustProvider.reset();
              setState(() {
                currentImage = img.decodeImage(widget.imageBytes)!;
              });
            },
            icon: const Icon(Icons.restart_alt),
            tooltip: "إعادة الإعدادات",
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: Center(child: Image.memory(displayBytes))),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ElevatedButton.icon(
                onPressed: _rotate,
                icon: const Icon(Icons.rotate_90_degrees_ccw),
                label: const Text("تدوير"),
              ),
              ElevatedButton.icon(
                onPressed: _flip,
                icon: const Icon(Icons.flip),
                label: const Text("عكس"),
              ),
              ElevatedButton.icon(
                onPressed: _share,
                icon: const Icon(Icons.share),
                label: const Text("مشاركة"),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
