import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExitService {
  static Future<void> exitConfirmation(BuildContext context) async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari game?'),
        content: const Text('Apakah Anda yakin ingin keluar dari game?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (keluar == true) {
      SystemNavigator.pop();
    }
  }
}
