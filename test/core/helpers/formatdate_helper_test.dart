import 'package:boilerplate/core/helpers/formatdate_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FormatDateHelper helper;

  setUpAll(FormatDateHelper.init);
  setUp(() => helper = FormatDateHelper());

  const iso = '2026-12-25T14:30:00';

  test('formats ISO dates with Indonesian month names', () {
    expect(helper.formatDate1(iso), '25-12-2026');
    expect(helper.formatDate2(iso), '2026-12-25');
    expect(helper.formatDate3(iso), '25 Desember 2026');
    expect(helper.formatDate4(iso), '25 Desember 2026 14:30 WIB');
    expect(helper.formatDate5(iso), '25-12-2026 14:30');
  });

  test('invalid input returns an empty string for every format', () {
    for (final format in [
      helper.formatDate1,
      helper.formatDate2,
      helper.formatDate3,
      helper.formatDate4,
      helper.formatDate5,
    ]) {
      expect(format('bukan tanggal'), '');
      expect(format(''), '');
    }
  });
}
