import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  Stream<AppUser?> userStream(String uid) => _db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? AppUser.fromDoc(d) : null);

  Stream<List<Product>> products() => _db
      .collection('products')
      .orderBy('name')
      .snapshots()
      .map((s) => s.docs.map(Product.fromDoc).toList());

  Future<void> updateProfile(String uid, Map<String, dynamic> data) =>
      _db.collection('users').doc(uid).update(data);

  Future<void> saveFcmToken(String uid, String token) =>
      _db.collection('users').doc(uid).update({'fcmToken': token});

  /// Creates the order. This is the document that appears live in the Admin Panel.
  Future<String> placeOrder({
    required AppUser user,
    required List<CartItem> items,
    required num total,
    required String address,
    required double? lat,
    required double? lng,
    required String paymentId,
    required String paymentMethod,
  }) async {
    final isDealer = user.isApprovedDealer;
    final ref = await _db.collection('orders').add({
      'userId': user.uid,
      'userName': user.name,
      'userEmail': user.email,
      'userPhone': user.phone,
      'userRole': isDealer ? 'dealer' : 'customer',
      'items': items
          .map((i) => {
                'productId': i.product.id,
                'name': i.product.name,
                'qty': i.qty,
                'price': i.product.priceFor(isDealer),
              })
          .toList(),
      'total': total,
      'status': 'placed',
      'paymentId': paymentId,
      'paymentMethod': paymentMethod,
      'address': address,
      'lat': lat,
      'lng': lng,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> myOrders(String uid) => _db
      .collection('orders')
      .where('userId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .snapshots();

  Future<void> createServiceRequest({
    required AppUser user,
    required String type,
    required String productName,
    required String issue,
    required DateTime preferredDate,
    required String address,
  }) =>
      _db.collection('serviceRequests').add({
        'userId': user.uid,
        'userName': user.name,
        'userPhone': user.phone,
        'type': type,
        'productName': productName,
        'issue': issue,
        'preferredDate': Timestamp.fromDate(preferredDate),
        'address': address,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      });

  Stream<QuerySnapshot<Map<String, dynamic>>> myServiceRequests(String uid) => _db
      .collection('serviceRequests')
      .where('userId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .snapshots();
}
