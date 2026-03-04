import 'package:cached_network_image/cached_network_image.dart';
import 'package:company_products/currency_provider.dart';
import 'package:company_products/screens/common/image_preview_screen.dart';
import 'package:company_products/screens/common/image_zoom_screen.dart';
import 'package:company_products/screens/const/shared_function.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map product;
  const ProductDetailScreen({super.key, required this.product});

  Widget specRowP(String title, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF7E1F35),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title + ' :',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget specRowS(String title, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title + ' :',
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, color: Colors.black),
          ),
        ],
      ),
    );
  }

  String formatCamera(String? value) {
    if (value == null || value.trim().isEmpty) return '-';

    // إضافة MP بعد كل رقم مفصول بـ "+"
    return value.split('+').map((e) => '${e.trim()}MP').join(' + ');
  }

  String formatRam(String? value) {
    if (value == null || value.trim().isEmpty) return '-';

    // إضافة GB بعد كل رقم مفصول بـ "+"
    return value.split('+').map((e) => '${e.trim()}GB').join(' + ');
  }

  @override
  Widget build(BuildContext context) {
    final currencyProvider = Provider.of<CurrencyProvider>(context);
    final ScreenshotController screenshotController = ScreenshotController();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF7E1F35),
          title: const Text("تفاصيل المنتج"),
          actions: [
            IconButton(
              onPressed: () async {
                final imageBytes = await SharedFunction.generateScreenshot(
                  screenshotController,
                );
                if (imageBytes != null && context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => ImagePreviewScreen(imageBytes: imageBytes),
                    ),
                  );
                }
              },
              icon: Icon(Icons.share),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Screenshot(
            controller: screenshotController,
            child: Container(
              padding: EdgeInsets.all(8),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // القسم العلوي (معلومات أساسية)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => ImageZoomScreen(
                                    imageUrl: product['imageUrl'],
                                  ),
                            ),
                          );
                        },
                        child: CachedNetworkImage(
                          imageUrl: product['imageUrl'],
                          height: 120,
                          width: 120,

                          fit: BoxFit.fitHeight,
                          placeholder:
                              (context, url) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                          errorWidget:
                              (context, url, error) => SizedBox(
                                height: 120,
                                width: 120,
                                child: const Icon(Icons.broken_image, size: 50),
                              ),
                        ),
                      ),

                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product['name'],
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text("الموديل: ${product['model']}"),
                            const SizedBox(height: 4),
                            Text(
                              "السعر: ${((double.tryParse(product['price'].toString()) ?? 0) * currencyProvider.conversionRate).round()} ${currencyProvider.currencySymbol}",
                              style: const TextStyle(color: Color(0xFF7E1F35)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  const Divider(),

                  const SizedBox(height: 6),
                  specRowP(
                    "الكاميرا الخلفية",
                    product['backCamera'] == '-'
                        ? '-'
                        : formatCamera(product['backCamera']),
                  ),
                  specRowS(
                    "الكاميرا الأمامية",
                    product['frontCamera'] == '-'
                        ? '-'
                        : formatCamera(product['frontCamera']),
                  ),
                  specRowP(
                    "مساحة التخزين",
                    product['storage'] == '-' ? '-' : product['storage'] + 'GB',
                  ),
                  specRowS(
                    "الذاكرة RAM",
                    product['ram'] == '-' ? '-' : formatRam(product['ram']),
                  ),
                  specRowP("المعالج", product['processor'] ?? '-'),
                  specRowS("البطارية", product['battery'] ?? '-'),
                  specRowP(
                    "حجم الشاشة",
                    product['screenSize'] == '-'
                        ? '-'
                        : product['screenSize'] + 'inch',
                  ),
                  specRowS("SIM", product['sim'] ?? '-'),
                  specRowP("الشبكة", product['network'] ?? '-'),
                  specRowS(
                    "النظام",
                    product['os'] == '-' ? '-' : 'Android ' + product['os'],
                  ),
                  // specRowP("تاريخ الاصدار", product['releaseDate'] ?? '-'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
