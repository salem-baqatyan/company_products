import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';

class SqlDb extends ChangeNotifier {
  static Database? _db;

  Future<Database?> get db async {
    if (_db == null) {
      _db = await intialDb();
      return _db;
    } else {
      return _db;
    }
  }

  Future<Database> intialDb() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, 'database.db');
    Database mydb = await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return mydb;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
CREATE TABLE products (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT,
  model TEXT,
  price TEXT,
  imageUrl TEXT,
  backCamera TEXT,
  frontCamera TEXT,
  storage TEXT,
  ram TEXT,
  processor TEXT,
  battery TEXT,
  screenSize TEXT,
  sim TEXT,
  network TEXT,
  os TEXT,
  releaseDate TEXT
)
''');

    //     // 👇 إدخال البيانات الافتراضية للجوالات
    //     await db.rawInsert('''
    // INSERT INTO products (name, model, price, imageUrl, backCamera, frontCamera, storage, ram, processor, battery, screenSize, sim, network, os)
    // VALUES
    // ("NOTE30", "NOTE30", "-", "https://i0.wp.com/lt-yemen.com/wp-content/uploads/2021/10/NOTE30.png?resize=768%2C768&ssl=1", "64MP+2MP+8MP+2MP", "32MP", "256GB", "8GB", "MTK G90T 2.0GHz", "5000mAh", "6.81 انش", "G+C أو G+G", "-", "Android 11.0"),
    // ("NOTE20S", "NOTE20S", "-", "https://i0.wp.com/lt-yemen.com/wp-content/uploads/2021/10/NOTE20s.png?resize=768%2C768&ssl=1", "48MP+2MP+8MP+2MP", "25MP", "128GB", "6GB", "MediaTek Helio P70 2.0GHz", "4500mAh", "6.56 انش", "CDMA-GSM أو GSM-GSM", "-", "Android 10 Q"),
    // ("P20", "P20", "-", "https://i0.wp.com/lt-yemen.com/wp-content/uploads/2021/10/P20.png?fit=1024%2C1024&ssl=1", "13MP+5MP", "8MP", "64GB", "3GB", "Qualcomm SDM439 1.95GHz", "5500mAh", "6.217 انش", "GSM+CDMA أو GSM", "-", "Android 9 Pie"),
    // ("P9i", "P9i", "-", "https://i0.wp.com/lt-yemen.com/wp-content/uploads/2021/10/P9i.png?resize=768%2C768&ssl=1", "13MP", "5MP", "32GB", "2GB", "Quad-core 2016 MHz", "4000mAh", "5.46 انش", "GSM+CDMA أو GSM", "-", "Android 9 Pie")
    // ''');

    //     debugPrint('✅ Insert default phones into products table');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {}

  Future<String> getDatabasePath() async {
    String databasePath = await getDatabasesPath();
    return join(databasePath, 'database.db');
  }

  Future<void> deleteMyDatabase() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, 'database.db');
    await deleteDatabase(path);
  }

  /// ✅ نسخ احتياطي إلى اي مجلد
  Future<void> backupDatabase() async {
    String dbPath = await getDatabasePath();
    File dbFile = File(dbPath);

    if (!await dbFile.exists()) {
      debugPrint('❌ قاعدة البيانات غير موجودة!');
      return;
    }

    String? backupDir = await FilePicker.platform.getDirectoryPath();
    if (backupDir != null) {
      final now = DateTime.now();
      final fileName =
          'backup_${now.year}-${now.month}-${now.day}_${now.hour}-${now.minute}-${now.second}.db';
      final backupPath = join(backupDir, fileName);

      // ✅ نسخ المحتوى يدويًا لتفادي مشاكل read-only
      final newFile = await File(backupPath).create();
      await newFile.writeAsBytes(await dbFile.readAsBytes());

      debugPrint('✅ تم النسخ الاحتياطي بنجاح إلى: $backupPath');
    } else {
      debugPrint('❌ تم إلغاء النسخ الاحتياطي');
    }
  }

  /// ✅ استعادة نسخة من ملف .db يحدده المستخدم
  Future<void> restoreDatabase() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
      );

      if (result != null && result.files.single.path != null) {
        String backupFilePath = result.files.single.path!;
        String dbPath = await getDatabasePath();
        File dbFile = File(dbPath);

        // حذف القاعدة القديمة
        if (await dbFile.exists()) {
          await dbFile.delete();
        }

        // ✅ نسخ المحتوى يدويًا لتفادي read-only
        final newDbFile = await File(dbPath).create();
        await newDbFile.writeAsBytes(await File(backupFilePath).readAsBytes());

        // ✅ إعادة فتح الاتصال بالقاعدة
        if (_db != null) {
          await _db!.close();
          _db = null;
        }
        _db = await openDatabase(dbPath);
        notifyListeners();

        print('✅ تم استعادة النسخة الاحتياطية بنجاح');
      } else {
        print('⚠️ لم يتم اختيار أي ملف');
      }
    } catch (e) {
      print('❌ خطأ أثناء استعادة النسخة الاحتياطية: $e');
    }
  }

  Future<dynamic> readData(String sql) async {
    Database? mydb = await db;
    List<Map> response = await mydb!.rawQuery(sql);
    notifyListeners();
    return response;
  }

  Future<dynamic> insertData(String sql) async {
    Database? mydb = await db;
    int response = await mydb!.rawInsert(sql);
    return response;
  }

  Future<dynamic> updateData(String sql) async {
    Database? mydb = await db;
    int response = await mydb!.rawUpdate(sql);
    return response;
  }

  Future<dynamic> deleteData(String sql) async {
    Database? mydb = await db;
    int response = await mydb!.rawDelete(sql);
    return response;
  }
}
