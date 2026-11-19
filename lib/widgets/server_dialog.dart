import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';

/// Lets the user paste the address of their SinPlay sync server.
Future<void> showServerDialog(BuildContext context) async {
  final settings = context.read<SettingsController>();
  final initial = isPlaceholderServer(settings.serverUrl) ? '' : settings.serverUrl;
  final controller = TextEditingController(text: initial);
  String? problem;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text('Long Distance server', style: AppTheme.heading(18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Apne deploy kiye server ka address daalo, jaise wss://naam.onrender.com',
              style: AppTheme.body(12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.url,
              autocorrect: false,
              style: AppTheme.body(14),
              decoration: InputDecoration(
                labelText: 'wss:// address',
                errorText: problem,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final v = controller.text.trim();
              if (!isValidServerUrl(v)) {
                setState(() => problem = 'ws:// ya wss:// se shuru hona chahiye');
                return;
              }
              await settings.setServerUrl(v);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
