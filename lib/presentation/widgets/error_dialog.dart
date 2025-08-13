import 'package:flutter/material.dart';
class ErrorDialog {
  static Future<void> show(BuildContext context, String message) {
    return showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Error'), content: Text(message),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
    ));
  }
}
