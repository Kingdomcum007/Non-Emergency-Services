// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/app_header.dart';
import '../widgets/delete_account_dialog.dart';
import 'personal_info_screen.dart';
import 'login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'Settings'),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person, color: AppColors.secondaryBlue),
            title: const Text('Personal Info'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PersonalInfoScreen()),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.delete, color: AppColors.dangerRed),
            title: const Text('Delete Account'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final c = await showDeleteAccountDialog(context);
              if (c == true && context.mounted) {
                final ok = await context.read<AuthController>().deleteAccount();
                if (ok && context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (r) => false,
                  );
                }
              }
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.textGrey),
            title: const Text('Log out'),
            onTap: () async {
              await context.read<AuthController>().logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (r) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
