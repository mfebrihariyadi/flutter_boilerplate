import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// Format tanggal berlocale Indonesia. Panggil [init] sekali saat bootstrap
/// sebelum memakai helper ini (sudah dilakukan di `main.dart`).
///
/// Semua method menerima string ISO-8601 dan mengembalikan string kosong bila
/// input tidak valid.
class FormatDateHelper {
  static const String locale = 'id';

  static Future<void> init() => initializeDateFormatting(locale);

  final DateFormat format1 = DateFormat('dd-MM-yyyy', locale);
  final DateFormat format2 = DateFormat('yyyy-MM-dd', locale);
  final DateFormat format3 = DateFormat('dd MMMM yyyy', locale);
  final DateFormat format4 = DateFormat('dd MMMM yyyy HH:mm', locale);
  final DateFormat format5 = DateFormat('dd-MM-yyyy HH:mm', locale);

  /// `25-12-2026`
  String formatDate1(String date) => _format(format1, date);

  /// `2026-12-25`
  String formatDate2(String date) => _format(format2, date);

  /// `25 Desember 2026`
  String formatDate3(String date) => _format(format3, date);

  /// `25 Desember 2026 14:30 WIB`
  String formatDate4(String date) {
    final formatted = _format(format4, date);
    return formatted.isEmpty ? '' : '$formatted WIB';
  }

  /// `25-12-2026 14:30`
  String formatDate5(String date) => _format(format5, date);

  static String _format(DateFormat format, String date) {
    final parsed = DateTime.tryParse(date);
    return parsed == null ? '' : format.format(parsed);
  }
}
