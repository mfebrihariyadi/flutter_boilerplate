import 'package:flutter/material.dart';

/// Palet dasar aplikasi. Ganti nilai di sini untuk menyesuaikan branding;
/// komponen core (filter, header bar) membaca warna dari kelas ini.
class ColorConstant {
  ColorConstant._();

  static const Color text = Colors.black;

  static const Color primary = Color(0xFF047BF3);
  static const Color secondary = Color(0xFF1D61BD);
  static const Color alternative1 = Color.fromRGBO(245, 136, 66, 1);
  static const Color alternative2 = Color(0xFF1D61BD);

  static const Color grey = Color(0xFF808080);
  static const Color white = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E2E2);

  static const Color title = Color.fromRGBO(51, 51, 51, 1);
  static const Color subtitle = Color.fromARGB(255, 73, 73, 73);

  // Warna semantik
  static const Color dangerous = Color.fromRGBO(220, 76, 100, 1);
  static const Color warning = Color.fromRGBO(228, 161, 27, 1);
  static const Color success = Color.fromRGBO(20, 164, 77, 1);

  static LinearGradient get gradA => LinearGradient(
    colors: [primary, primary.withValues(alpha: .5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
