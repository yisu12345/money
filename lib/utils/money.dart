import 'package:intl/intl.dart';

String money(int cents, String code) => NumberFormat.currency(
  locale: 'en_US',
  symbol: code == 'CNY' ? '￥' : r'$',
  decimalDigits: 2,
).format(cents / 100);
int parseCents(String input) {
  final value = input.trim().replaceAll(',', '.');
  final parts = value.split('.');
  return RegExp(r'^\d{1,12}(\.\d{1,2})?$').hasMatch(value)
      ? int.parse(parts.first) * 100 +
            int.parse((parts.length == 2 ? parts.last : '').padRight(2, '0'))
      : 0;
}
