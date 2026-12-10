//هاد الملف خاص بالالوان الموحدة لكل التطبيق

import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF1E4D3B);      // أخضر داكن هادئ
  static const Color secondary = Color(0xFFD9822B);    // عنبر دافئ للأزرار المميزة
  static const Color background = Color(0xFFF8F7F4);   // خلفية ورقية مريحة للعين
  static const Color surface = Colors.white;           // لون البطاقات والنماذج
  static const Color textPrimary = Color(0xFF1C1F1D);  // نص أساسي واضح
  static const Color textSecondary = Color(0xFF646E68);// نص ثانوي للتفاصيل
  static const Color border = Color(0xFFE2E6E3);       // حدود خفيفة ومرتبة
}