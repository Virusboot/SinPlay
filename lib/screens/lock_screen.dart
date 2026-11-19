import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// PIN entry. Shown at app start when a PIN is set (privacy for couples).
class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _pin = '';
  bool _wrong = false;

  void _press(String d) {
    if (_pin.length >= 4) return;
    final settings = context.read<SettingsController>();
    settings.tap();
    setState(() {
      _pin += d;
      _wrong = false;
    });
    if (_pin.length == 4) {
      final ok = settings.verifyPin(_pin);
      if (ok) {
        settings.thud();
        widget.onUnlocked();
      } else {
        settings.thud();
        setState(() {
          _wrong = true;
          _pin = '';
        });
      }
    }
  }

  void _back() {
    if (_pin.isEmpty) return;
    context.read<SettingsController>().tap();
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    return NightScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.panelElevated,
                  border: Border.all(
                    color: _wrong ? AppColors.crimsonBright : AppColors.goldSoft,
                    width: 1.5,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: (_wrong ? AppColors.crimsonBright : AppColors.gold)
                          .withValues(alpha: 0.35),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: Icon(
                  _wrong ? Icons.lock_reset_rounded : Icons.lock_outline_rounded,
                  color: _wrong ? AppColors.crimsonBright : AppColors.goldSoft,
                  size: 34,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'SINPLAY',
                style: AppTheme.heading(22).copyWith(letterSpacing: 2.5),
              ),
              const SizedBox(height: 6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  _wrong ? 'Galat PIN! Dobara koshish karein.' : 'Enter 4-Digit Security PIN',
                  key: ValueKey<bool>(_wrong),
                  style: AppTheme.body(
                    13,
                    color: _wrong ? AppColors.crimsonBright : AppColors.textMuted,
                    weight: _wrong ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // PIN Indicator Dots
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(4, (i) {
                  final filled = i < _pin.length;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: filled ? 18 : 14,
                    height: filled ? 18 : 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: filled ? AppColors.royalGold : null,
                      color: filled ? null : Colors.transparent,
                      border: Border.all(
                        color: filled ? AppColors.goldSoft : AppColors.gold.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                      boxShadow: filled
                          ? <BoxShadow>[
                              BoxShadow(
                                color: AppColors.gold.withValues(alpha: 0.6),
                                blurRadius: 12,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 34),

              // Keypad
              SizedBox(
                width: 280,
                child: GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  physics: const NeverScrollableScrollPhysics(),
                  children: <Widget>[
                    for (final d in <String>['1', '2', '3', '4', '5', '6', '7', '8', '9'])
                      _key(d, () => _press(d)),
                    const SizedBox.shrink(),
                    _key('0', () => _press('0')),
                    _actionKey(Icons.backspace_outlined, _back),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _key(String label, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.panelElevated.withValues(alpha: 0.9),
            AppColors.nightSoft.withValues(alpha: 0.95),
          ],
        ),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.28),
          width: 1.2,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          splashColor: AppColors.gold.withValues(alpha: 0.2),
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: AppTheme.heading(24, color: AppColors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionKey(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.panel.withValues(alpha: 0.4),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.18),
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          splashColor: AppColors.crimson.withValues(alpha: 0.2),
          onTap: onTap,
          child: Center(
            child: Icon(icon, color: AppColors.goldSoft, size: 22),
          ),
        ),
      ),
    );
  }
}
