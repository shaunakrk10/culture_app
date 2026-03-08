import 'package:flutter/material.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const AppHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      backgroundColor: const Color(0xFF115E59),
      foregroundColor: Colors.white,
      elevation: 0,
      leading: const Icon(Icons.hourglass_empty_rounded),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}