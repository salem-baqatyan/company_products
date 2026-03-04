import 'package:cached_network_image/cached_network_image.dart';
import 'package:company_products/currency_provider.dart';
import 'package:company_products/screens/common/image_zoom_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProductDetailAdminScreen extends StatelessWidget {
  final Map product;
  const ProductDetailAdminScreen({super.key, required this.product});

  Widget specRowP(String title, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFD4AF37),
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

  @override
  Widget build(BuildContext context) {
    final currencyProvider = Provider.of<CurrencyProvider>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFFD4AF37), // ذهبي راقٍ
          title: const Text("تفاصيل المنتج"),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // القسم العلوي (معلومات أساسية)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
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
                      width: 120,
                      height: 120,
                      fit: BoxFit.fitHeight,
                      placeholder:
                          (context, url) =>
                              const Center(child: CircularProgressIndicator()),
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
              const SizedBox(height: 12),

              const Divider(),

              const SizedBox(height: 12),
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
                product['ram'] == '-' ? '-' : product['ram'] + 'GB',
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
              specRowP("تاريخ الاصدار", product['releaseDate'] ?? '-'),
            ],
          ),
        ),
      ),
    );
  }
}
