// استيراد نفس المكتبات المستخدمة في AddProductScreen
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../sqldb.dart';

class EditProductScreen extends StatefulWidget {
  final Map product;
  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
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
    'sim': TextEditingController(),
    'network': TextEditingController(),
    'os': TextEditingController(),
    'releaseDate': TextEditingController(),
  };

  File? _selectedImage;
  String? _imageUrl;
  bool isSD = false;
  Map<String, bool> checkBoxValues = {};

  @override
  void initState() {
    super.initState();
    for (var key in controllers.keys) {
      controllers[key]!.text = widget.product[key]?.toString() ?? '';
    }
    _imageUrl = widget.product['imageUrl'];

    // معالجة قيم الشبكة
    final networkList = widget.product['network']?.toString().split(', ') ?? [];
    for (var net in ['5G', '4G', '3G', '2G', '1x']) {
      checkBoxValues[net] = networkList.contains(net);
    }

    // معالجة SD
    isSD = controllers['sim']!.text.contains('+ SD');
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
      return storage.from('product.images').getPublicUrl(fileName);
    }
    return null;
  }

  void updateSimField() {
    final base = 'GSM+CDMA , GSM+GSM';
    controllers['sim']!.text = isSD ? '$base + SD' : base;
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
            ),
          ),
        ],
      ),
    );
  }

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

  Future<void> updateProduct() async {
    if (_formKey.currentState!.validate()) {
      final values = controllers.map(
        (key, controller) => MapEntry(key, controller.text.trim()),
      );

      String? newImageUrl = _imageUrl;
      if (_selectedImage != null) {
        newImageUrl = await uploadImageToSupabase(_selectedImage!);
      }

      final sqlDb = Provider.of<SqlDb>(context, listen: false);
      final updateSql = '''
      UPDATE products SET
        name = "${values['name']}",
        model = "${values['model']}",
        price = "${values['price']}",
        imageUrl = "$newImageUrl",
        backCamera = "${values['backCamera']}",
        frontCamera = "${values['frontCamera']}",
        storage = "${values['storage']}",
        ram = "${values['ram']}",
        processor = "${values['processor']}",
        battery = "${values['battery']}",
        screenSize = "${values['screenSize']}",
        sim = "${values['sim']}",
        network = "${values['network']}",
        os = "${values['os']}",
        releaseDate = "${values['releaseDate']}"
      WHERE id = ${widget.product['id']}
      ''';
      await sqlDb.updateData(updateSql);

      try {
        final result = await InternetAddress.lookup('example.com');
        if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
          final client = Supabase.instance.client;
          await client
              .from('products')
              .update({...values, 'imageUrl': newImageUrl})
              .eq('id', widget.product['id']);
        }
      } catch (_) {}

      if (mounted) Navigator.pop(context);
    }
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
          title: const Text('تعديل المنتج'),
          backgroundColor: const Color(0xFFD4AF37),
        ),
        body: SingleChildScrollView(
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
                            ? Image.file(_selectedImage!, fit: BoxFit.cover)
                            : (_imageUrl != null
                                ? CachedNetworkImage(
                                  imageUrl: _imageUrl!,
                                  fit: BoxFit.cover,
                                )
                                : const Text('اضغط لتغيير صورة المنتج')),
                  ),
                ),
                const SizedBox(height: 16),
                buildTwoTextField(
                  'اسم الجوال',
                  controllers['name']!,
                  'الموديل',
                  controllers['model']!,
                  suffixIconR: Icons.phone_android,
                  suffixIconL: Icons.abc,
                ),
                buildTextField(
                  'السعر',
                  controllers['price']!,
                  suffixIcon: Icons.monetization_on,
                  keyboardType: TextInputType.number,
                ),
                const Divider(),
                buildTwoTextField(
                  'الكاميرا الخلفية',
                  controllers['backCamera']!,
                  'الكاميرا الامامية',
                  controllers['frontCamera']!,
                  suffixTextR: 'MP',
                  suffixIconR: Icons.camera_alt,
                  suffixTextL: 'MP',
                  suffixIconL: Icons.camera,
                ),
                buildTwoTextField(
                  'التخزين',
                  controllers['storage']!,
                  'RAM',
                  controllers['ram']!,
                  suffixTextR: 'GB',
                  suffixIconR: Icons.sd_storage,
                  suffixTextL: 'GB',
                  suffixIconL: Icons.memory,
                ),
                buildTextField(
                  'المعالج',
                  controllers['processor']!,
                  suffixIcon: Icons.memory,
                ),
                buildTextField(
                  'البطارية',
                  controllers['battery']!,
                  suffixIcon: Icons.battery_5_bar,
                ),
                buildTextField(
                  'حجم الشاشة',
                  controllers['screenSize']!,
                  suffixIcon: Icons.phone_android,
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children:
                      [
                        '1x',
                        '2G',
                        '3G',
                        '4G',
                        '5G',
                      ].map((e) => buildCheckBox(e, e)).toList(),
                ),
                buildTextField(
                  'النظام',
                  controllers['os']!,
                  suffixText: 'Android',
                  suffixIcon: Icons.android,
                  keyboardType: TextInputType.text,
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
                  onPressed: updateProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 32,
                    ),
                  ),
                  child: const Text('تحديث المنتج'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
