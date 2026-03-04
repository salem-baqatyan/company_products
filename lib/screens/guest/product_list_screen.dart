import 'package:cached_network_image/cached_network_image.dart';
import 'package:company_products/currency_provider.dart';
import 'package:company_products/screens/admin/product_list_admin_screen.dart';
import 'package:company_products/screens/const/my_flutter_app_icons.dart';
import 'package:company_products/screens/guest/product_detail_screen.dart';
import 'package:company_products/subabase.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../sqldb.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<Map> products = [];
  List<Map> filteredProducts = [];
  int logoTapCount = 0;
  TextEditingController searchController = TextEditingController();
  TextEditingController adminNameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  Future<void> loadProducts() async {
    SqlDb db = Provider.of<SqlDb>(context, listen: false);
    List<Map> result = await db.readData(
      "SELECT * FROM products ORDER BY releaseDate DESC",
    );
    setState(() {
      products = result;
      filteredProducts = result;
    });
  }

  Future<void> _syncAndLoadProducts() async {
    await ProductService().syncFromCloud();
    await loadProducts();
  }

  @override
  void initState() {
    super.initState();
    _syncAndLoadProducts();
  }

  void filterProducts(String query) {
    final filtered =
        products.where((product) {
          return product['name'].toString().toLowerCase().contains(
                query.toLowerCase(),
              ) ||
              product['model'].toString().toLowerCase().contains(
                query.toLowerCase(),
              );
        }).toList();

    setState(() {
      filteredProducts = filtered;
    });
  }

  void handleLogoTap() {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('تسجيل دخول المسؤول'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'اسم المستخدم'),
                  controller: adminNameController,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'كلمة المرور'),
                  controller: passwordController,
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    final username = adminNameController.text.trim();
                    final password = passwordController.text;
                    final result =
                        await Supabase.instance.client
                            .from('users')
                            .select()
                            .eq('userName', username)
                            .eq('password', password)
                            .maybeSingle();

                    if (result != null) {
                      if (mounted) {
                        adminNameController.clear();
                        passwordController.clear();
                        Navigator.of(context).pop();
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProductListAdminScreen(),
                          ),
                        );
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'اسم المستخدم أو كلمة المرور غير صحيحة',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: const Text('دخول'),
                ),
              ],
            ),
          ),
    );

    Future.delayed(const Duration(seconds: 1), () {
      logoTapCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sqlDb = Provider.of<SqlDb>(context, listen: false);
    final currencyProvider = Provider.of<CurrencyProvider>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF7E1F35), // عنابي
          title: const Text(
            'منتجات الشركة',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: GestureDetector(
              onDoubleTap: handleLogoTap,
              child: Image.asset(
                'assets/logo/logo.png',
                height: 40,
              ), // تأكد من وجود الشعار داخل assets
            ),
          ),

          actions: [
            IconButton(
              icon: Text(
                currencyProvider.isDollar ? '\$' : 'ر.س',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              onPressed: () {
                currencyProvider.toggleCurrency();
              },
            ),

            IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  builder:
                      (_) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.download),
                            title: const Text('تحميل آخر التحديثات من الجهاز'),
                            onTap: () async {
                              // TODO: تنفيذ التحديثات
                              await sqlDb.restoreDatabase();
                              await loadProducts();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('تم تحميل اخر التحديثات بنجاح'),
                                ),
                              );
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.info),
                            title: const Text('عن المطور'),
                            onTap: () {
                              showAboutDialog(
                                context: context,
                                applicationName: "منتجات شركة LT",
                                applicationVersion: "الاصدار: 1.0.0",
                                applicationLegalese:
                                    "كل الحقوق محفوظة لعام 2025",
                                applicationIcon: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Image.asset(
                                    'assets/logo/logo.png',
                                    height: 40,
                                  ),
                                ),
                                children: [
                                  Center(
                                    child: const Text(
                                      "تم تطويره بواسطة المبرمج سالم باقطيان",
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10.0),
                                    child: Center(
                                      child: Column(
                                        children: [
                                          const Text(
                                            "للتواصل",
                                            style: TextStyle(fontSize: 18),
                                          ),
                                          socialButtons(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                );
              },
            ),
          ],
        ),

        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              TextField(
                controller: searchController,
                onChanged: filterProducts,
                decoration: InputDecoration(
                  hintText: 'بحث عن اسم أو موديل',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _syncAndLoadProducts,
                  child: GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: filteredProducts.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.75,
                        ),
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => ProductDetailScreen(product: product),
                            ),
                          );
                        },
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: CachedNetworkImage(
                                  imageUrl: product['imageUrl'],
                                  fit: BoxFit.fitHeight,
                                  width: double.infinity,
                                  placeholder:
                                      (context, url) => const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                  errorWidget:
                                      (context, url, error) =>
                                          const Icon(Icons.image, size: 50),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  children: [
                                    Text(
                                      product['name'],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      product['model'],
                                      style: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      '${((double.tryParse(product['price'].toString()) ?? 0) * currencyProvider.conversionRate).round()} ${currencyProvider.currencySymbol}',
                                      style: const TextStyle(
                                        color: Color(0xFF7E1F35),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget socialButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () {
            final Uri launchUri = Uri(
              scheme: 'https',
              host: 'api.whatsapp.com',
              path: 'send',
              queryParameters: {'phone': "967775445127", 'text': ""},
            );
            launchUrl(launchUri);
          },
          icon: const Icon(
            SocialIcon.whatsapp,
            color: Color(0xFF7E1F35),
            size: 25,
          ),
        ),
        IconButton(
          onPressed: () {
            final Uri launchUri = Uri(
              scheme: 'sms',
              path: "775445127",
              queryParameters: {'body': ""},
            );
            launchUrl(launchUri);
          },
          icon: const Icon(Icons.mail, color: Color(0xFF7E1F35), size: 25),
        ),
        IconButton(
          onPressed: () {
            final Uri launchUri = Uri(scheme: 'tel', path: "775445127");
            launchUrl(launchUri);
          },
          icon: const Icon(Icons.phone, color: Color(0xFF7E1F35), size: 25),
        ),
      ],
    );
  }
}
