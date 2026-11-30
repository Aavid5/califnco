import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/providers.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  Color _statusColor(String s) {
    switch (s) {
      case 'confirmed':
        return Colors.blue;
      case 'shipped':
        return Colors.orange;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Order history')),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder(
              stream: ref.read(firestoreProvider).myOrders(user.uid),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(
                      child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('${snap.error}'),
                  ));
                }
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs;
                if (docs.isEmpty) return const Center(child: Text('No orders yet'));
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final d = docs[i].data();
                    final items = (d['items'] as List?) ?? [];
                    final ts = (d['createdAt'] as dynamic)?.toDate();
                    final status = (d['status'] ?? 'placed') as String;
                    return Card(
                      child: ExpansionTile(
                        title: Text('Order #${docs[i].id.substring(0, 6).toUpperCase()}'),
                        subtitle: Text(
                            '${ts != null ? DateFormat('d MMM y, h:mm a').format(ts) : 'Just now'}  •  ₹${d['total']}'),
                        trailing: Chip(
                          label: Text(status.toUpperCase(),
                              style: const TextStyle(fontSize: 11, color: Colors.white)),
                          backgroundColor: _statusColor(status),
                          visualDensity: VisualDensity.compact,
                        ),
                        children: [
                          for (final it in items)
                            ListTile(
                              dense: true,
                              title: Text('${it['name']}'),
                              trailing: Text('x${it['qty']}  ₹${it['price']}'),
                            ),
                          ListTile(
                            dense: true,
                            leading: const Icon(Icons.location_on_outlined),
                            title: Text('${d['address'] ?? ''}'),
                            subtitle: Text('Payment: ${d['paymentMethod'] ?? ''}'),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
