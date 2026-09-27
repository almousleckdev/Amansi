import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/env_config_provider.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';
import '../../../user_auth/presentation/screens/phone_entry_screen.dart';
import '../../../user_auth/presentation/screens/set_password_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirm = await showAmansiConfirmationDialog(
      context: context,
      title: 'Logout',
      content: 'Are you sure you want to log out?',
      confirmText: 'Logout',
      cancelText: 'Cancel',
      isDestructive: true,
    );
    if (!confirm) return;

    await ref.read(authTokenStoreProvider).clear();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (context) => const PhoneEntryScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(envConfigProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text('Amansi (${env.environment})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.location_on_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (context) => const AddressListScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.lock_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (context) => const SetPasswordScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context, ref),
          ),
        ],
      ),
      body: const ShimmerListView(itemCount: 6),
    );
  }
}
