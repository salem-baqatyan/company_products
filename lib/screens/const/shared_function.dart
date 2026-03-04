import 'dart:typed_data';
import 'package:screenshot/screenshot.dart';
import 'package:image/image.dart' as img;
import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

class SharedFunction {
  static Future<Uint8List?> generateScreenshot(
    ScreenshotController screenshotController,
  ) async {
    final Uint8List? capturedImage = await screenshotController.capture();
    if (capturedImage == null) {
      print("❌ لم يتم التقاط الصورة");
      return null;
    }
    return capturedImage;
  }
}
