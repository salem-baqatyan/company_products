import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ImageAdjustProvider extends ChangeNotifier {
  bool _isFlipped = false;
  int _rotationAngle = 0; // 0, 90, 180, 270

  bool get isFlipped => _isFlipped;
  int get rotationAngle => _rotationAngle;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isFlipped = prefs.getBool('isFlipped') ?? false;
    _rotationAngle = prefs.getInt('rotationAngle') ?? 0;
    notifyListeners();
  }

  void setFlipped(bool value) async {
    _isFlipped = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('isFlipped', value);
  }

  void setRotationAngle(int angle) async {
    _rotationAngle = angle % 360;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('rotationAngle', _rotationAngle);
  }

  void reset() async {
    _isFlipped = false;
    _rotationAngle = 0;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isFlipped');
    await prefs.remove('rotationAngle');
  }
}
