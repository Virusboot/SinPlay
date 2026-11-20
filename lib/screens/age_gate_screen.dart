import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class AgeGateScreen extends StatefulWidget {
  const AgeGateScreen({super.key, required this.onPassed});

  final VoidCallback onPassed;

  @override
  State<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends State<AgeGateScreen> {
  bool _age = false;
  bool _consent = false;
  bool _respect = false;

  bool get _allChecked => _age && _consent && _respect;

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsController>();

    return Scaffold(
      backgroundColor: AppColors.night,
      body: NightBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // SinPlay Logo Emblem
                  const SinPlayLogo(height: 110),
                  const SizedBox(height: 18),

                  // 18+ Gold Pill Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.gold, width: 1.2),
                      color: AppColors.gold.withValues(alpha: 0.1),
                    ),
                    child: Text(
                      '18+',
                      style: AppTheme.heading(14, color: AppColors.gold).copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title
                  Text(
                    'Adult Game (18+)',
                    style: AppTheme.heading(24).copyWith(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  // Subtitle
                  Text(
                    'This game is for adults only. By continuing, you confirm that you are 18 years or older and agree to play with mutual consent.',
                    textAlign: TextAlign.center,
                    style: AppTheme.body(13, color: AppColors.textMuted).copyWith(
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3 Checkbox Oath Tiles
                  _buildOathTile(
                    checked: _age,
                    text: 'I am 18+ and agree to the Terms, Safety and Consent rules.',
                    onTap: () {
                      settings.tap();
                      setState(() => _age = !_age);
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildOathTile(
                    checked: _consent,
                    text: 'I understand this is a consensual experience between adults.',
                    onTap: () {
                      settings.tap();
                      setState(() => _consent = !_consent);
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildOathTile(
                    checked: _respect,
                    text: "I agree to respect my partner's boundaries at all times.",
                    onTap: () {
                      settings.tap();
                      setState(() => _respect = !_respect);
                    },
                  ),

                  const SizedBox(height: 32),

                  // Continue Gold Pill Button
                  SizedBox(
                    width: double.infinity,
                    child: GlowButton(
                      label: 'Continue',
                      icon: Icons.arrow_forward_rounded,
                      onTap: _allChecked
                          ? () async {
                              settings.thud();
                              await settings.confirmAge();
                              widget.onPassed();
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOathTile({
    required bool checked,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: checked
              ? AppColors.panelElevated
              : AppColors.panel.withValues(alpha: 0.6),
          border: Border.all(
            color: checked ? AppColors.gold : Colors.white.withValues(alpha: 0.1),
            width: checked ? 1.2 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: checked ? AppColors.gold : Colors.transparent,
                border: Border.all(
                  color: checked ? AppColors.gold : AppColors.gold.withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
              child: checked
                  ? const Icon(Icons.check, size: 16, color: AppColors.goldText)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                text,
                style: AppTheme.body(
                  13,
                  color: checked ? Colors.white : AppColors.textMuted,
                  weight: checked ? FontWeight.w600 : FontWeight.w400,
                ).copyWith(height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
