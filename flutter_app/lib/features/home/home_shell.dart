import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../cart/cart_screen.dart';
import '../catalog/catalog_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';
import '../service/service_screen.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;
  bool _notifInit = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final cartCount = ref.watch(cartProvider).fold<int>(0, (s, e) => s + e.qty);

    // Register FCM token once the user profile is loaded
    if (user != null && !_notifInit) {
      _notifInit = true;
      ref.read(notificationProvider).init(user.uid, ref.read(firestoreProvider));
    }

    final pages = [
      const CatalogScreen(),
      const CartScreen(),
      const OrdersScreen(),
      const ServiceScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: Column(
        children: [
          if (user != null && user.isDealer && !user.isApprovedDealer)
            MaterialBanner(
              content: Text(user.dealerStatus == 'rejected'
                  ? 'Your dealer request was rejected. You see retail prices.'
                  : 'Dealer approval pending. Wholesale prices unlock once approved.'),
              leading: const Icon(Icons.hourglass_top),
              actions: const [SizedBox.shrink()],
            ),
          Expanded(child: pages[_index]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Shop'),
          NavigationDestination(
            icon: Badge(
                isLabelVisible: cartCount > 0,
                label: Text('$cartCount'),
                child: const Icon(Icons.shopping_cart_outlined)),
            label: 'Cart',
          ),
          const NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
          const NavigationDestination(icon: Icon(Icons.build_outlined), label: 'Service'),
          const NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
