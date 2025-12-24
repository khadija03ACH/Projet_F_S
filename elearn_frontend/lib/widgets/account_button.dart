import 'package:flutter/material.dart';

import '../services/auth_storage.dart';
import '../pages/login_page.dart';
import '../pages/profile_page.dart';

class AccountButton extends StatefulWidget {
  const AccountButton({super.key});

  @override
  State<AccountButton> createState() => _AccountButtonState();
}

class _AccountButtonState extends State<AccountButton> {
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkToken();
  }

  Future<void> _checkToken() async {
    final token = await AuthStorage.getToken();
    if (mounted) {
      setState(() {
        _loggedIn = token != null && token.isNotEmpty;
      });
    }
  }

  Future<void> _logout(BuildContext context) async {
    await AuthStorage.clearToken();
    if (!mounted) return;
    setState(() {
      _loggedIn = false;
    });
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.person_outline),
      onSelected: (value) async {
        if (value == 'profile') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfilePage()),
          );
        } else if (value == 'logout') {
          await _logout(context);
        }
      },
      itemBuilder: (context) {
        if (_loggedIn) {
          return const [
            PopupMenuItem(
              value: 'profile',
              child: Text('Profil'),
            ),
            PopupMenuItem(
              value: 'logout',
              child: Text('Se déconnecter'),
            ),
          ];
        } else {
          return const [];
        }
      },
    );
  }
}
