import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../core/config.dart';
import '../../providers/providers.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _address = TextEditingController();
  final _razorpay = Razorpay();
  LatLng? _pos;
  bool _busy = false;
  String _method = 'razorpay'; // razorpay | cod

  @override
  void initState() {
    super.initState();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
    final saved = ref.read(currentUserProvider).value?.address ?? '';
    _address.text = saved;
  }

  @override
  void dispose() {
    _razorpay.clear();
    _address.dispose();
    super.dispose();
  }

  Future<void> _useMyLocation() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        _snack('Location permission denied. Type your address instead.');
        return;
      }
      final p = await Geolocator.getCurrentPosition();
      setState(() => _pos = LatLng(p.latitude, p.longitude));
    } catch (e) {
      _snack('Could not get location: $e');
    }
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _pay() async {
    if (_address.text.trim().length < 8) {
      _snack('Please enter a full delivery address');
      return;
    }
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;

    if (_method == 'cod') {
      await _createOrder(paymentId: 'COD', method: 'cod');
      return;
    }

    final total = ref.read(cartTotalProvider);
    setState(() => _busy = true);
    _razorpay.open({
      'key': AppConfig.razorpayKey, // rzp_test_ key = test mode, no real money
      'amount': (total * 100).round(), // paise
      'name': 'Califnco Water Store',
      'description': 'Order payment (TEST MODE)',
      'prefill': {'contact': user.phone, 'email': user.email},
    });
  }

  void _onPaymentSuccess(PaymentSuccessResponse r) =>
      _createOrder(paymentId: r.paymentId ?? 'razorpay', method: 'razorpay');

  void _onPaymentError(PaymentFailureResponse r) {
    setState(() => _busy = false);
    _snack('Payment failed: ${r.message ?? 'cancelled'}');
  }

  Future<void> _createOrder({required String paymentId, required String method}) async {
    final user = ref.read(currentUserProvider).value!;
    final items = ref.read(cartProvider);
    final total = ref.read(cartTotalProvider);
    setState(() => _busy = true);
    try {
      final id = await ref.read(firestoreProvider).placeOrder(
            user: user,
            items: items,
            total: total,
            address: _address.text.trim(),
            lat: _pos?.latitude,
            lng: _pos?.longitude,
            paymentId: paymentId,
            paymentMethod: method,
          );
      await ref.read(firestoreProvider).updateProfile(user.uid, {'address': _address.text.trim()});

      final short = id.substring(0, 6).toUpperCase();
      final n = ref.read(notificationProvider);
      // fire-and-forget; never block the order on notifications
      n.sendOrderEmail(toEmail: user.email, toName: user.name, orderId: short, total: total);
      if (user.phone.isNotEmpty) n.sendOrderSms(phone: user.phone, orderId: short);

      ref.read(cartProvider.notifier).clear();
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
      _snack('Order #$short placed successfully!');
    } catch (e) {
      _snack('Could not place order: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = ref.watch(cartTotalProvider);
    final cart = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Delivery address', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _address,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'House no, street, city, pincode'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _useMyLocation,
            icon: const Icon(Icons.my_location),
            label: const Text('Pin my location on map'),
          ),
          if (_pos != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FlutterMap(
                  options: MapOptions(initialCenter: _pos!, initialZoom: 15),
                  children: [
                    // OpenStreetMap tiles: free, no API key / credit card
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.califnco.purifier_app',
                    ),
                    MarkerLayer(markers: [
                      Marker(
                        point: _pos!,
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text('Payment', style: Theme.of(context).textTheme.titleMedium),
          RadioListTile<String>(
            value: 'razorpay',
            groupValue: _method,
            onChanged: (v) => setState(() => _method = v!),
            title: const Text('Pay online (Razorpay, test mode)'),
            subtitle: const Text('Card / UPI / Netbanking'),
          ),
          RadioListTile<String>(
            value: 'cod',
            groupValue: _method,
            onChanged: (v) => setState(() => _method = v!),
            title: const Text('Cash on delivery'),
          ),
          const SizedBox(height: 16),
          Text('Order summary', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final i in cart)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(child: Text('${i.product.name} x${i.qty}')),
                ],
              ),
            ),
          const Divider(height: 24),
          Row(
            children: [
              const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('₹${total.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _busy ? null : _pay,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            child: _busy
                ? const SizedBox(
                    height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(_method == 'cod' ? 'Place order' : 'Pay ₹${total.toStringAsFixed(0)}'),
          ),
        ),
      ),
    );
  }
}
