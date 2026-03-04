import 'package:supabase_flutter/supabase_flutter.dart';
import 'sqldb.dart';

class ProductService {
  final _supabase = Supabase.instance.client;
  final SqlDb _localDb = SqlDb();

  /// المزامنة من Supabase إلى SQLite فقط
  Future<void> syncFromCloud() async {
    final isConnected = await _checkInternetConnection();
    if (!isConnected) return;

    // 1. جلب البيانات من Supabase
    final supabaseData = await _supabase
        .from('products')
        .select()
        .order('releaseDate', ascending: false);

    // 2. مسح البيانات المحلية
    await _localDb.deleteData("DELETE FROM products");

    // 3. إدخال البيانات الجديدة محليًا
    for (var item in supabaseData) {
      await _localDb.insertData('''
        INSERT INTO products (
          id, name, model, price, imageUrl, backCamera, frontCamera,
          storage, ram, processor, battery, screenSize, sim, network, os, releaseDate
        ) VALUES (
          ${item['id']}, "${item['name']}", "${item['model']}", "${item['price']}", "${item['imageUrl']}",
          "${item['backCamera']}", "${item['frontCamera']}", "${item['storage']}", "${item['ram']}",
          "${item['processor']}", "${item['battery']}", "${item['screenSize']}", "${item['sim']}",
          "${item['network']}", "${item['os']}", "${item['releaseDate']}"
        )
      ''');
    }
  }

  Future<bool> _checkInternetConnection() async {
    try {
      final response = await _supabase.from('products').select().limit(1);
      return response != null;
    } catch (_) {
      return false;
    }
  }
}
