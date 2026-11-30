import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import '../core/config.dart';
import 'firestore_service.dart';

/// FCM push + EmailJS (email) + TextBee (SMS), all on free tiers.
class NotificationService {
  final _fcm = FirebaseMessaging.instance;

  Future<void> init(String uid, FirestoreService fs) async {
    await _fcm.requestPermission();
    final token = await _fcm.getToken();
    if (token != null) await fs.saveFcmToken(uid, token);
    _fcm.onTokenRefresh.listen((t) => fs.saveFcmToken(uid, t));
  }

  Future<void> sendOrderEmail({
    required String toEmail,
    required String toName,
    required String orderId,
    required num total,
  }) async {
    try {
      await http.post(
        Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
        headers: {'Content-Type': 'application/json', 'origin': 'http://localhost'},
        body: jsonEncode({
          'service_id': AppConfig.emailJsServiceId,
          'template_id': AppConfig.emailJsTemplateId,
          'user_id': AppConfig.emailJsPublicKey,
          'template_params': {
            'to_email': toEmail,
            'to_name': toName,
            'order_id': orderId,
            'total': total.toString(),
          },
        }),
      );
    } catch (_) {/* notification failure must never block an order */}
  }

  Future<void> sendOrderSms({required String phone, required String orderId}) async {
    try {
      await http.post(
        Uri.parse(
            'https://api.textbee.dev/api/v1/gateway/devices/${AppConfig.textBeeDeviceId}/send-sms'),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': AppConfig.textBeeApiKey,
        },
        body: jsonEncode({
          'recipients': [phone],
          'message': 'Califnco: your order #$orderId has been placed. Thank you!',
        }),
      );
    } catch (_) {}
  }
}
