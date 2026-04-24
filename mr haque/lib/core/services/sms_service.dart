import 'package:hive/hive.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

class SmsService {
  static Future<bool> checkSmsPermission() async {
    final status = await Permission.sms.status;
    return status.isGranted;
  }

  static Future<bool> requestSmsPermission() async {
    final status = await Permission.sms.request();
    return status.isGranted;
  }

  static String buildSmsMessage({
    required String workerName,
    required double amount,
    required String note,
    required double balance,
    required String businessName,
    String language = 'hinglish',
  }) {
    final amountStr = '₹${amount.toStringAsFixed(0)}';
    final balanceStr = '₹${balance.abs().toStringAsFixed(0)}';
    final balanceLabel = balance < 0 ? 'Aapka Baaki (Due)' : 'Advance';

    if (language == 'english') {
      return 'Hello $workerName,\nYou have been paid $amountStr ($note).\nRemaining Balance: $balanceStr\n\n- $businessName';
    } else if (language == 'hindi') {
      return 'नमस्ते $workerName,\nआपको $amountStr ($note) दिए गए हैं।\nबचा हुआ हिसाब: $balanceStr\n\n- $businessName';
    } else {
      // Hinglish (default)
      return 'Namaste $workerName,\nAapko $amountStr ($note) diye gaye hain.\nAapka bacha hua hisaab: $balanceStr\n\n- $businessName';
    }
  }

  static Future<bool> sendSms(String phone, String message) async {
    try {
      // Try using telephony for background SMS
      final hasPermission = await checkSmsPermission();
      if (hasPermission) {
        // Background SMS via telephony package would go here
        // For now, fall back to SMS deep link
        return await _openSmsApp(phone, message);
      } else {
        final granted = await requestSmsPermission();
        if (granted) {
          return await _openSmsApp(phone, message);
        } else {
          return await _openSmsApp(phone, message);
        }
      }
    } catch (e) {
      return await _openSmsApp(phone, message);
    }
  }

  static Future<bool> _openSmsApp(String phone, String message) async {
    final uri = Uri(
      scheme: 'sms',
      path: phone,
      queryParameters: {'body': message},
    );
    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri);
    }
    return false;
  }

  static Future<bool> sendWhatsApp(String phone, String message) async {
    // Remove leading + and spaces from phone
    final cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');
    final phoneWithCode = cleanPhone.startsWith('91') ? cleanPhone : '91$cleanPhone';

    final uri = Uri.parse(
      'https://wa.me/$phoneWithCode?text=${Uri.encodeComponent(message)}',
    );
    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }

  static void saveSmsToHistory({
    required String workerName,
    required String phone,
    required double amount,
    required String message,
  }) {
    final box = Hive.box('sms_history');
    final history = box.get('history', defaultValue: <dynamic>[]);
    final list = List<Map>.from(history as List);
    list.insert(0, {
      'worker_name': workerName,
      'phone': phone,
      'amount': amount,
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
    });
    // Keep only last 100
    if (list.length > 100) list.removeLast();
    box.put('history', list);
  }

  static List<Map> getSmsHistory() {
    final box = Hive.box('sms_history');
    final history = box.get('history', defaultValue: <dynamic>[]);
    return List<Map>.from(history as List);
  }
}
