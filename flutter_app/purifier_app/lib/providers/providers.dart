import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_user.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

final authServiceProvider = Provider((_) => AuthService());
final firestoreProvider = Provider((_) => FirestoreService());
final notificationProvider = Provider((_) => NotificationService());

final authStateProvider =
    StreamProvider<User?>((ref) => ref.watch(authServiceProvider).authChanges);

final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(firestoreProvider).userStream(user.uid);
});

final productsProvider =
    StreamProvider<List<Product>>((ref) => ref.watch(firestoreProvider).products());

final themeModeProvider = StateProvider<bool>((_) => false); // true = dark

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void add(Product p, {int qty = 1}) {
    final i = state.indexWhere((e) => e.product.id == p.id);
    if (i >= 0) {
      state = [
        for (var j = 0; j < state.length; j++)
          if (j == i) CartItem(state[j].product, qty: state[j].qty + qty) else state[j]
      ];
    } else {
      state = [...state, CartItem(p, qty: qty)];
    }
  }

  void setQty(String productId, int qty) {
    if (qty <= 0) {
      remove(productId);
      return;
    }
    state = [
      for (final e in state)
        if (e.product.id == productId) CartItem(e.product, qty: qty) else e
    ];
  }

  void remove(String productId) =>
      state = state.where((e) => e.product.id != productId).toList();

  void clear() => state = [];
}

final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartItem>>((_) => CartNotifier());

/// Total uses dealer price only for APPROVED dealers.
final cartTotalProvider = Provider<num>((ref) {
  final user = ref.watch(currentUserProvider).value;
  final isDealer = user?.isApprovedDealer ?? false;
  return ref
      .watch(cartProvider)
      .fold<num>(0, (sum, e) => sum + e.product.priceFor(isDealer) * e.qty);
});
