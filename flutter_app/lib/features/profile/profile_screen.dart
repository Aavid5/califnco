import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  bool _loaded = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final dark = ref.watch(themeModeProvider);

    if (user != null && !_loaded) {
      _loaded = true;
      _name.text = user.name;
      _phone.text = user.phone;
      _address.text = user.address;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(user.email),
                  subtitle: Text(user.isDealer
                      ? 'Dealer (${user.dealerStatus})'
                      : 'Customer'),
                ),
                const SizedBox(height: 12),
                TextField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Name')),
                const SizedBox(height: 12),
                TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Phone')),
                const SizedBox(height: 12),
                TextField(
                    controller: _address,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Default address')),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    await ref.read(firestoreProvider).updateProfile(user.uid, {
                      'name': _name.text.trim(),
                      'phone': _phone.text.trim(),
                      'address': _address.text.trim(),
                    });
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(const SnackBar(content: Text('Profile saved')));
                    }
                  },
                  child: const Text('Save'),
                ),
                const Divider(height: 32),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: dark,
                  onChanged: (v) => ref.read(themeModeProvider.notifier).state = v,
                  title: const Text('Dark mode'),
                  secondary: const Icon(Icons.dark_mode_outlined),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.logout),
                  title: const Text('Log out'),
                  onTap: () => ref.read(authServiceProvider).signOut(),
                ),
              ],
            ),
    );
  }
}
