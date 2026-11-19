import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Couples write their own truths, dares and curses. Stored only on device.
class CustomCardsScreen extends StatelessWidget {
  const CustomCardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final cards = settings.customCards;

    return NightScaffold(
      title: 'Custom Cards',
      body: Column(
        children: <Widget>[
          Expanded(
            child: cards.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.crimson.withValues(alpha: 0.15),
                              border: Border.all(color: AppColors.crimsonBright.withValues(alpha: 0.4)),
                            ),
                            child: const Icon(Icons.auto_awesome_motion_rounded, color: AppColors.goldSoft, size: 30),
                          ),
                          const SizedBox(height: 16),
                          Text('Abhi koi custom card nahi hai', style: AppTheme.heading(16)),
                          const SizedBox(height: 8),
                          Text(
                            'Apne dil ka koi personal truth, romantic dare ya naughty fantasy likho.\n'
                            'Naam ki jagah {partner} likhoge toh game saathi ka naam apne aap daal dega.',
                            textAlign: TextAlign.center,
                            style: AppTheme.body(13, color: AppColors.textMuted).copyWith(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    physics: const BouncingScrollPhysics(),
                    itemCount: cards.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final c = cards[i];
                      return Dismissible(
                        key: ValueKey<String>(c.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: AppColors.crimsonDeep,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Icon(Icons.delete_outline,
                              color: AppColors.goldSoft),
                        ),
                        onDismissed: (_) => settings.removeCustomCard(c.id),
                        child: GlassPanel(
                          padding: const EdgeInsets.all(18),
                          borderRadius: 22,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  PactBadge(
                                    '${c.realm.emoji} ${c.realm.label.toUpperCase()}',
                                    color: AppColors.goldSoft,
                                  ),
                                  PactBadge(
                                    '${c.level.emoji} ${c.level.label}',
                                    color: AppColors.crimsonBright,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(c.text, style: AppTheme.body(15, color: AppColors.textPrimary)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: GlowButton(
                label: 'Naya Card Likhein',
                icon: Icons.add_rounded,
                onTap: () => _openEditor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openEditor(BuildContext context) async {
    final settings = context.read<SettingsController>();
    final card = await showModalBottomSheet<GameCard>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.nightSoft,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _CardEditor(),
    );
    if (card != null) await settings.addCustomCard(card);
  }
}

class _CardEditor extends StatefulWidget {
  const _CardEditor();

  @override
  State<_CardEditor> createState() => _CardEditorState();
}

class _CardEditorState extends State<_CardEditor> {
  final TextEditingController _text = TextEditingController();
  Realm _realm = Realm.dare;
  Level _level = Level.flirty;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 22, 22, 22 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('Naya Custom Card', style: AppTheme.heading(20)),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textDim),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _text,
              maxLines: 3,
              maxLength: 220,
              onChanged: (_) => setState(() {}),
              style: AppTheme.body(15),
              decoration: const InputDecoration(
                labelText: 'Card Text',
                hintText: '{partner} ki aakhon mein 1 minute tak dekho...',
              ),
            ),
            const SizedBox(height: 8),
            const SectionLabel('Realm Chunein'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final r in Realm.values)
                  ChoiceChip(
                    label: Text('${r.emoji} ${r.label}'),
                    selected: _realm == r,
                    selectedColor: AppColors.crimson,
                    backgroundColor: AppColors.panel,
                    labelStyle: AppTheme.body(12),
                    onSelected: (_) => setState(() => _realm = r),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const SectionLabel('Intensity Level'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final l in Level.values)
                  ChoiceChip(
                    label: Text('${l.emoji} ${l.label}'),
                    selected: _level == l,
                    selectedColor: AppColors.crimson,
                    backgroundColor: AppColors.panel,
                    labelStyle: AppTheme.body(12),
                    onSelected: (_) => setState(() => _level = l),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: GlowButton(
                label: 'Card Save Karein',
                icon: Icons.check_circle_outline_rounded,
                onTap: _text.text.trim().length < 6
                    ? null
                    : () => Navigator.pop(
                          context,
                          GameCard(
                            id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
                            realm: _realm,
                            level: _level,
                            text: _text.text.trim(),
                            isCustom: true,
                          ),
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
