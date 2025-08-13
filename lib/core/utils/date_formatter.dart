import 'package:intl/intl.dart';

class DateFormatter {
  static String yMdHm(DateTime date) =>
      DateFormat('yyyy-MM-dd HH:mm').format(date);
}
