import 'package:flutter/material.dart';

enum AppDialogType { success, error, info, warning }

class AppDialog {
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    AppDialogType type = AppDialogType.info,
    String actionLabel = 'Close',
  }) async {
    final (icon, color) = switch (type) {
      AppDialogType.success => (Icons.check_circle_rounded, const Color(0xFF16845B)),
      AppDialogType.error => (Icons.error_rounded, const Color(0xFFCE3E43)),
      AppDialogType.warning => (Icons.warning_rounded, const Color(0xFFB7791F)),
      AppDialogType.info => (Icons.info_rounded, const Color(0xFF2875A8)),
    };
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: Icon(icon, color: color, size: 42),
        title: Text(title, textAlign: TextAlign.center),
        content: Text(message, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
