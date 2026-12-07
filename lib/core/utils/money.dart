import 'package:intl/intl.dart';

final NumberFormat _inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
final NumberFormat _inrWhole = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

/// Paise (integer, as stored on the server) -> "₹1,234.50". Whole rupees drop the ".00".
String rupees(int paise) => paise % 100 == 0 ? _inrWhole.format(paise / 100) : _inr.format(paise / 100);

/// Signed version for wallet lines: "+₹100" / "−₹60".
String signedRupees(int paise) => '${paise < 0 ? '−' : '+'}${rupees(paise.abs())}';
