import 'package:company_products/currency_provider.dart';
import 'package:company_products/image_adjust_provider.dart';
import 'package:company_products/screens/guest/product_list_screen.dart';
import 'package:company_products/sqldb.dart';
import 'package:company_products/subabase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SqlDb sqlDb = SqlDb(); // إنشاء كائن لقاعدة البيانات
  await sqlDb.intialDb(); // تهيئة قاعدة البيانات
  final imageAdjustProvider = ImageAdjustProvider();
  await imageAdjustProvider.loadSettings(); // تحميل الإعدادات قبل تشغيل التطبيق
  await Supabase.initialize(
    url: 'https://dzhrdxwajiljuojkbmul.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImR6aHJkeHdhamlsanVvamtibXVsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDg4NDcyNjUsImV4cCI6MjA2NDQyMzI2NX0.lk2os_IOc5Z4s_qZRPGel96bdmP8K59G77cmpuNCxV4', // 🔁 استبدل بـ anon key من Supabase
  );
  final service = ProductService();
  await service.syncFromCloud();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => sqlDb),
        ChangeNotifierProvider(create: (_) => CurrencyProvider()),
        ChangeNotifierProvider(create: (_) => imageAdjustProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        fontFamily: 'Cairo',
        useMaterial3: false,

        primaryColor: const Color(0xFF7C1C2A), // عنابي مستخرج من الشعار
        scaffoldBackgroundColor: Colors.white,

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF7C1C2A),
          foregroundColor: Colors.white,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF9C543), // ذهبي
            foregroundColor: Colors.black, // لون نص الزر
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),

        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.black87),
          titleLarge: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C1C2A),
          brightness: Brightness.light,
        ),
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar', 'AR')],
      locale: const Locale('ar', 'AR'),
      debugShowCheckedModeBanner: false,
      home: ProductListScreen(),
    );
  }
}
