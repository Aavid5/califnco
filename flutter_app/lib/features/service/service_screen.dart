import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/providers.dart';

class ServiceScreen extends ConsumerStatefulWidget {
  const ServiceScreen({super.key});

  @override
  ConsumerState<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends ConsumerState<ServiceScreen> {
  static const types = [
    'Installation',
    'Repair',
    'Filter / Membrane change',
    'Annual maintenance (AMC)'
  ];
  String _type = types.first;
  final _product = TextEditingController();
  final _issue = TextEditingController();
  final _address = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  bool _busy = false;

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    if (_product.text.trim().isEmpty || _address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product and address are required')));
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(firestoreProvider).createServiceRequest(
            user: user,
            type: _type,
            productName: _product.text.trim(),
            issue: _issue.text.trim(),
            preferredDate: _date,
            address: _address.text.trim(),
          );
      _product.clear();
      _issue.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Service request submitted')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    if (_address.text.isEmpty && (user?.address.isNotEmpty ?? false)) {
      _address.text = user!.address;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Book a service')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Service type'),
            items: [
              for (final t in types) DropdownMenuItem(value: t, child: Text(t))
            ],
            onChanged: (v) => setState(() => _type = v!),
          ),
          const SizedBox(height: 12),
          TextField(
              controller: _product,
              decoration: const InputDecoration(labelText: 'Product / model')),
          const SizedBox(height: 12),
          TextField(
              controller: _issue,
              maxLines: 2,
              decoration:
                  const InputDecoration(labelText: 'Describe the issue')),
          const SizedBox(height: 12),
          TextField(
              controller: _address,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Service address')),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title:
                Text('Preferred date: ${DateFormat('d MMM y').format(_date)}'),
            trailing:
                TextButton(onPressed: _pickDate, child: const Text('Change')),
          ),
          FilledButton(
            onPressed: _busy ? null : _submit,
            style:
                FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            child: const Text('Submit request'),
          ),
          const SizedBox(height: 24),
          Text('My requests', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (user != null)
            StreamBuilder(
              stream: ref.read(firestoreProvider).myServiceRequests(user.uid),
              builder: (context, snap) {
                if (!snap.hasData) return const SizedBox.shrink();
                final docs = snap.data!.docs;
                if (docs.isEmpty) return const Text('No service requests yet');
                return Column(
                  children: [
                    for (final d in docs)
                      Card(
                        child: ListTile(
                          title: Text('${d['type']} - ${d['productName']}'),
                          subtitle: Text('${d['issue']}'),
                          trailing: Chip(
                              label: Text('${d['status']}'.toUpperCase(),
                                  style: const TextStyle(fontSize: 11)),
                              visualDensity: VisualDensity.compact),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
