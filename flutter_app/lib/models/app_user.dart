import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role; // customer | dealer | admin
  final String dealerStatus; // none | pending | approved | rejected
  final String address;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.dealerStatus,
    required this.address,
  });

  bool get isDealer => role == 'dealer';
  bool get isApprovedDealer => isDealer && dealerStatus == 'approved';

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return AppUser(
      uid: doc.id,
      name: d['name'] ?? '',
      email: d['email'] ?? '',
      phone: d['phone'] ?? '',
      role: d['role'] ?? 'customer',
      dealerStatus: d['dealerStatus'] ?? 'none',
      address: d['address'] ?? '',
    );
  }
}
