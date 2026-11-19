import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/server_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    return NightScaffold(
      title: 'Settings',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        physics: const BouncingScrollPhysics(),
        children: <Widget>[
          GlassPanel(
            padding: const EdgeInsets.all(20),
            borderRadius: 24,
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Haptics (Vibrations)',
                    style: AppTheme.body(15, weight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Dice aur card par tactile haptic vibration',
                    style: AppTheme.body(12, color: AppColors.textMuted),
                  ),
                  activeTrackColor: AppColors.crimson,
                  value: settings.haptics,
                  onChanged: settings.setHaptics,
                ),
                Divider(color: AppColors.gold.withValues(alpha: 0.15), height: 20),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Privacy Lock (PIN)',
                    style: AppTheme.body(15, weight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Require 4-digit security PIN on launch',
                    style: AppTheme.body(12, color: AppColors.textMuted),
                  ),
                  activeTrackColor: AppColors.crimson,
                  value: settings.hasPin,
                  onChanged: (on) async {
                    if (on) {
                      final pin = await _askPin(context);
                      if (pin != null) await settings.setPin(pin);
                    } else {
                      await settings.removePin();
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          GlassPanel(
            padding: const EdgeInsets.all(18),
            borderRadius: 24,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.violet.withValues(alpha: 0.2),
                ),
                child: const Icon(Icons.cloud_outlined, color: AppColors.goldSoft),
              ),
              title: Text('Long Distance Server', style: AppTheme.body(15, weight: FontWeight.w600)),
              subtitle: Text(
                isPlaceholderServer(settings.serverUrl)
                    ? 'Default Server • Tap to edit URL'
                    : settings.serverUrl,
                style: AppTheme.body(12, color: AppColors.textMuted),
              ),
              trailing: const Icon(Icons.edit_outlined, color: AppColors.gold, size: 20),
              onTap: () => showServerDialog(context),
            ),
          ),

          const SizedBox(height: 16),

          GlassPanel(
            padding: const EdgeInsets.all(20),
            borderRadius: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionLabel('Total Privacy Guarantee'),
                const SizedBox(height: 4),
                Text(
                  'Aapka koi account ya phone number store nahi hota. Saara data aapke phone mein local rehta hai. '
                  'Long distance rooms band hote hi turant expire aur destroy ho jaate hain. '
                  'Telegram ya third party apps ke calls is app se bilkul alag hain.',
                  style: AppTheme.body(12, color: AppColors.textMuted).copyWith(height: 1.5),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          GlassPanel(
            padding: const EdgeInsets.all(20),
            borderRadius: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionLabel('Consent & Safe Play'),
                const SizedBox(height: 4),
                Text(
                  'Ye anubhav sirf aapas ki khushi aur pyar badhane ke liye hai. '
                  'Kabhi bhi kisi bhi moment par Safe Word ya Skip button ka prayog karein. '
                  '"No" ka aadar har waqt anivarya hai.',
                  style: AppTheme.body(12, color: AppColors.textMuted).copyWith(height: 1.5),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          Center(
            child: Column(
              children: <Widget>[
                const PactBadge('SINPLAY • EDITION 1.0', color: AppColors.goldSoft),
                const SizedBox(height: 8),
                Text(
                  'Crafted with Passion for Couples',
                  style: AppTheme.body(11, color: AppColors.textDim),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<String?> _askPin(BuildContext context) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Security PIN Set Karein', style: AppTheme.heading(18)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 4,
          autofocus: true,
          style: AppTheme.body(22, weight: FontWeight.w700),
          textAlign: TextAlign.center,
          decoration: const InputDecoration(
            hintText: '••••',
            counterText: '',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppTheme.body(14, color: AppColors.textMuted)),
          ),
          GlowButton(
            label: 'Save PIN',
            compact: true,
            onTap: () {
              final v = controller.text.trim();
              if (RegExp(r'^\d{4}$').hasMatch(v)) Navigator.pop(ctx, v);
            },
          ),
        ],
      ),
    );
  }
}
