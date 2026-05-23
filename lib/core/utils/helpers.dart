import 'package:intl/intl.dart';

String formattedDate(String dateStr) {
  try {
    final dateTime = DateTime.parse(dateStr);
    return DateFormat('d MMMM yyyy').format(dateTime); // e.g., 23 September 2023
  } catch (e) {
    return dateStr; // fallback in case parsing fails
  }
}
