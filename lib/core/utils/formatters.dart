import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'es_EC',
    symbol: '\$',
    decimalDigits: 2,
  );

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  static final DateFormat _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm');

  static final DateFormat _timeFormat = DateFormat('HH:mm');

  static String formatCurrency(num amount) {
    return _currencyFormat.format(amount);
  }

  static String formatDate(DateTime date) {
    return _dateFormat.format(date.toLocal());
  }

  static String formatDateTime(DateTime date) {
    return _dateTimeFormat.format(date.toLocal());
  }

  static String formatTime(DateTime date) {
    return _timeFormat.format(date.toLocal());
  }
}
