import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../sqldb.dart';

// ... import statements كما هي

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> controllers = {
    'name': TextEditingController(),
    'model': TextEditingController(),
    'price': TextEditingController(),
    'backCamera': TextEditingController(),
    'frontCamera': TextEditingController(),
    'storage': TextEditingController(),
    'ram': TextEditingController(),
    'processor': TextEditingController(),
    'battery': TextEditingController(),
    'screenSize': TextEditingController(),
    'sim': TextEditingController(text: 'GSM+CDMA , GSM+GSM'),
    'network': TextEditingController(),
    'os': TextEditingController(),
    'releaseDate': TextEditingController(),
  };
  bool isSD = false;

  File? _selectedImage;
  bool _isUploading = false;

  @override
  void dispose() {
    for (var controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  Future<String?> uploadImageToSupabase(File imageFile) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final storage = Supabase.instance.client.storage;
    final response = await storage
        .from('product.images')
        .upload(
          fileName,
          imageFile,
          fileOptions: const FileOptions(upsert: true),
        );

    if (response != null) {
      final publicUrl = storage.from('product.images').getPublicUrl(fileName);
      return publicUrl;
    }
    return null;
  }

  Future<void> saveProduct() async {
    if (_formKey.currentState!.validate() && _selectedImage != null) {
      setState(() => _isUploading = true);

      // رفع الصورة
      String? imageUrl;
      if (_selectedImage != null) {
        imageUrl = await uploadImageToSupabase(_selectedImage!);
      }

      final sqlDb = Provider.of<SqlDb>(context, listen: false);
      final values = controllers.map((key, value) {
        final text = value.text.trim();
        return MapEntry(key, text.isEmpty ? '-' : text);
      });

      // 1. إدخال المنتج في Supabase
      final supabase = Supabase.instance.client;
      await supabase.from('products').insert({
        'name': values['name'],
        'model': values['model'],
        'price': values['price'],
        'imageUrl': imageUrl,
        'backCamera': values['backCamera'],
        'frontCamera': values['frontCamera'],
        'storage': values['storage'],
        'ram': values['ram'],
        'processor': values['processor'],
        'battery': values['battery'],
        'screenSize': values['screenSize'],
        'sim': values['sim'],
        'network': values['network'],
        'os': values['os'],
        'releaseDate': values['releaseDate'],
      });

      // 2. حفظ المنتج محليًا
      final insertSql = '''
      INSERT INTO products (
        name, model, price, imageUrl, backCamera, frontCamera,
        storage, ram, processor, battery, screenSize, sim, network, os, releaseDate
      ) VALUES (
        "${values['name']}", "${values['model']}", "${values['price']}", "$imageUrl",
        "${values['backCamera']}", "${values['frontCamera']}", "${values['storage']}",
        "${values['ram']}", "${values['processor']}", "${values['battery']}",
        "${values['screenSize']}", "${values['sim']}", "${values['network']}",
        "${values['os']}", "${values['releaseDate']}"
      )
    ''';
      await sqlDb.insertData(insertSql);

      setState(() => _isUploading = false);
      if (mounted) Navigator.pop(context);
    }
  }

  Widget buildTextField(
    String label,
    TextEditingController controller, {
    String? suffixText,
    IconData? suffixIcon,
    TextInputType? keyboardType,
    bool? isDate = false,
    bool? isReadOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: isReadOnly!,
        onTap: isDate == false ? null : () => _selectDate(context),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffixText,
          suffixIcon: Icon(suffixIcon),
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (label == 'اسم الجوال' || label == 'الموديل' || label == 'السعر') {
            return (value == null || value.isEmpty) ? 'هذا الحقل مطلوب' : null;
          }
          return null;
        },
      ),
    );
  }

  Widget buildTwoTextField(
    String labelR,
    TextEditingController controllerR,
    String labelL,
    TextEditingController controllerL, {
    String? suffixTextR,
    String? suffixTextL,
    IconData? suffixIconR,
    IconData? suffixIconL,
    TextInputType? keyboardTypeR,
    TextInputType? keyboardTypeL,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 175,
            child: TextFormField(
              controller: controllerR,
              keyboardType: keyboardTypeR,
              decoration: InputDecoration(
                labelText: labelR,
                suffixText: suffixTextR,
                suffixIcon: Icon(suffixIconR),

                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (labelR == 'اسم الجوال' ||
                    labelR == 'الموديل' ||
                    labelR == 'السعر') {
                  return (value == null || value.isEmpty)
                      ? 'هذا الحقل مطلوب'
                      : null;
                }
                return null;
              },
            ),
          ),
          SizedBox(
            width: 175,
            child: TextFormField(
              controller: controllerL,
              keyboardType: keyboardTypeL,
              decoration: InputDecoration(
                labelText: labelL,
                suffixText: suffixTextL,
                suffixIcon: Icon(suffixIconL),

                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (labelL == 'اسم الجوال' ||
                    labelL == 'الموديل' ||
                    labelL == 'السعر') {
                  return (value == null || value.isEmpty)
                      ? 'هذا الحقل مطلوب'
                      : null;
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  Map<String, bool> checkBoxValues = {};
  Widget buildCheckBox(String key, String label) {
    checkBoxValues.putIfAbsent(key, () => false);
    return Column(
      children: [
        Text(label),
        Checkbox(
          value: checkBoxValues[key],
          onChanged: (val) {
            setState(() {
              checkBoxValues[key] = val!;
              final ordered = ['5G', '4G', '3G', '2G', '1x'];
              final selected =
                  ordered.where((e) => checkBoxValues[e] == true).toList();
              controllers['network']!.text = selected.join(', ');
            });
          },
        ),
      ],
    );
  }

  void updateSimField() {
    final base = 'GSM+CDMA , GSM+GSM';
    controllers['sim']!.text = isSD ? '$base + SD' : base;
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickeddate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFFD4AF37), // Header background color
              onPrimary: Colors.white, // Header text color
              onSurface: Colors.black, // Text color on the calendar
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.black87, // Button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (pickeddate != null) {
      setState(() {
        controllers['releaseDate']!.text = DateFormat(
          'yyyy-MM-dd',
        ).format(pickeddate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إضافة منتج جديد'),
          backgroundColor: const Color(0xFFD4AF37),
        ),
        body:
            _isUploading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: pickImage,
                          child: Container(
                            height: 180,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child:
                                _selectedImage != null
                                    ? Image.file(
                                      _selectedImage!,
                                      fit: BoxFit.cover,
                                    )
                                    : const Text('اضغط لاختيار صورة المنتج'),
                          ),
                        ),
                        const SizedBox(height: 16),

                        buildTwoTextField(
                          'اسم الجوال',
                          controllers['name']!,
                          suffixIconR: Icons.phone_android,
                          'الموديل',
                          controllers['model']!,
                          suffixIconL: Icons.abc,
                        ),
                        buildTextField(
                          'السعر',
                          controllers['price']!,
                          suffixIcon: Icons.monetization_on,
                          keyboardType: TextInputType.number,
                        ),

                        const Divider(),

                        // buildSectionTitle('المواصفات التفصيلية'),
                        buildTwoTextField(
                          'الكاميرا الخلفية',
                          controllers['backCamera']!,
                          suffixTextR: 'MP',
                          suffixIconR: Icons.camera_alt,
                          keyboardTypeR: TextInputType.phone,

                          'الكاميرا الامامية',
                          controllers['frontCamera']!,
                          suffixTextL: 'MP',
                          suffixIconL: Icons.camera_rear,
                          keyboardTypeL: TextInputType.phone,
                        ),
                        buildTwoTextField(
                          'التخزين',
                          controllers['storage']!,
                          suffixTextR: 'GB',
                          suffixIconR: Icons.sd_storage,
                          keyboardTypeR: TextInputType.number,

                          'RAM',
                          controllers['ram']!,
                          suffixTextL: 'GB',
                          suffixIconL: Icons.straighten_outlined,
                          keyboardTypeL: TextInputType.number,
                        ),
                        buildTextField(
                          'المعالج',
                          controllers['processor']!,
                          suffixIcon: Icons.view_compact_alt_outlined,
                        ),
                        buildTextField(
                          'البطارية',
                          controllers['battery']!,
                          suffixIcon: Icons.battery_5_bar,
                        ),
                        buildTextField(
                          'حجم الشاشة',
                          controllers['screenSize']!,
                          suffixIcon: Icons.screenshot_rounded,
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: buildTextField(
                                'SIM',
                                controllers['sim']!,
                                suffixIcon: Icons.sim_card,
                                isReadOnly: true,
                              ),
                            ),
                            Column(
                              children: [
                                const Text('SD'),
                                Checkbox(
                                  value: isSD,
                                  onChanged: (val) {
                                    setState(() {
                                      isSD = val!;
                                      updateSimField();
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),

                        buildTextField(
                          'الشبكة',
                          controllers['network']!,
                          suffixIcon: Icons.network_cell,
                          isReadOnly: true,
                        ),
                        // buildTitle('الشبكة'),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            buildCheckBox('1x', '1x'),
                            buildCheckBox('2G', '2G'),
                            buildCheckBox('3G', '3G'),
                            buildCheckBox('4G', '4G'),
                            buildCheckBox('5G', '5G'),
                          ],
                        ),

                        buildTextField(
                          'النظام',
                          controllers['os']!,
                          suffixText: 'Android',
                          suffixIcon: Icons.android,
                          keyboardType: TextInputType.number,
                        ),
                        buildTextField(
                          'تاريخ الاصدار',
                          controllers['releaseDate']!,
                          suffixIcon: Icons.date_range,
                          isDate: true,
                          isReadOnly: true,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: saveProduct,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4AF37),
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 32,
                            ),
                          ),
                          child: const Text('حفظ المنتج'),
                        ),
                      ],
                    ),
                  ),
                ),
      ),
    );
  }
}
