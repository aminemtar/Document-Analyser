import 'package:flutter/material.dart' hide Text;
import '../l10n/tr_text.dart';
import '../services/usage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/theme_mode_selector.dart';
import '../widgets/common.dart';
import '../services/ad_service.dart';
import '../l10n/locale_controller.dart';
import '../widgets/language_sheet.dart';
import 'paywall_page.dart';

class ProfilePage extends StatelessWidget {
  final bool remindersEnabled;
  final ValueChanged<bool> onRemindersChanged;
  final VoidCallback onBackup;
  final VoidCallback onRestore;
  const ProfilePage(
      {super.key,
      required this.remindersEnabled,
      required this.onRemindersChanged,
      required this.onBackup,
      required this.onRestore});

  @override
  Widget build(BuildContext context) => PageBody(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        heading('Your profile', 'Manage your workspace preferences.'),
        const SizedBox(height: 22),
        Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
                color: AppColors.surface, borderRadius: BorderRadius.circular(22)),
            child: Column(children: [
              CircleAvatar(
                  radius: 34,
                  backgroundColor: AppColors.accentSoft,
                  child: Text('M',
                      style: TextStyle(
                          color: blue,
                          fontSize: 27,
                          fontWeight: FontWeight.w800))),
              SizedBox(height: 12),
              Text('My workspace',
                  style: TextStyle(
                      color: navy, fontWeight: FontWeight.w800, fontSize: 17)),
              SizedBox(height: 4),
              Text('Personal account',
                  style: TextStyle(color: muted, fontSize: 13)),
            ])),
        const SizedBox(height: 14),
        const _PlanCard(),
        sectionTitle('Preferences'),
        const _LanguageRow(),
        Card(
            margin: const EdgeInsets.only(bottom: 9),
            child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        iconChip(Icons.dark_mode_outlined, blue,
                            size: 40, glyph: 20),
                        const SizedBox(width: 16),
                        Text('Appearance',
                            style: TextStyle(
                                color: navy,
                                fontWeight: FontWeight.w700,
                                fontSize: 14)),
                      ]),
                      const SizedBox(height: 12),
                      const ThemeModeSelector(),
                    ]))),
        Card(
            margin: const EdgeInsets.only(bottom: 9),
            child: SwitchListTile(
                secondary: iconChip(Icons.notifications_none_rounded, blue, size: 40, glyph: 20),
                title: Text('Date reminders',
                    style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
                subtitle: Text(
                    'A notification at 9:00 the day before and on the day of dates found in your documents',
                    style: TextStyle(color: muted, fontSize: 12)),
                value: remindersEnabled,
                onChanged: onRemindersChanged)),
        sectionTitle('Your data'),
        Card(
            margin: const EdgeInsets.only(bottom: 9),
            child: ListTile(
                leading: iconChip(Icons.cloud_upload_outlined, blue, size: 40, glyph: 20),
                title: Text('Back up analyses',
                    style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
                subtitle: Text(
                    'Save your library and analyses to a file (original files are not included)',
                    style: TextStyle(color: muted, fontSize: 12)),
                onTap: onBackup)),
        Card(
            margin: const EdgeInsets.only(bottom: 9),
            child: ListTile(
                leading: iconChip(Icons.settings_backup_restore_rounded, blue, size: 40, glyph: 20),
                title: Text('Restore from backup',
                    style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
                subtitle: Text('Add analyses from a DocuMind backup file',
                    style: TextStyle(color: muted, fontSize: 12)),
                onTap: onRestore)),
        const _AdPrivacyRow(),
        const SettingsRow(
            icon: Icons.lock_outline_rounded,
            title: 'Privacy & security',
            subtitle: 'Your files stay in your workspace'),
        const SettingsRow(
            icon: Icons.help_outline_rounded,
            title: 'Help & support',
            subtitle: 'Get assistance'),
        const SizedBox(height: 18),
        Center(
            child: Text('DocuMind AI  ·  Version 1.0.0',
                style: TextStyle(color: muted, fontSize: 12))),
      ]));
}

/// Shows the current plan and what is left of the free allowance. Tapping it
/// opens the paywall and refreshes when the user comes back.
class _PlanCard extends StatefulWidget {
  const _PlanCard();
  @override
  State<_PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<_PlanCard> {
  bool isPro = false;
  int left = UsageService.freeMonthlyAnalyses;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final pro = await UsageService.isPro();
    final remaining = await UsageService.remaining();
    if (mounted) {
      setState(() {
        isPro = pro;
        left = remaining;
      });
    }
  }

  Future<void> _open() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const PaywallPage()));
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    const total = UsageService.freeMonthlyAnalyses;
    final used = ((total - left) / total).clamp(0.0, 1.0);
    return InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: _open,
        child: Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppColors.heroGradient),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                      color: blue.withValues(alpha: .25),
                      blurRadius: 22,
                      offset: const Offset(0, 10))
                ]),
            child: Stack(children: [
              PositionedDirectional(
                  end: -28,
                  top: -34,
                  child: Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: .07)))),
              PositionedDirectional(
                  end: 34,
                  bottom: -40,
                  child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: .05)))),
              Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .16),
                                  borderRadius: BorderRadius.circular(14)),
                              child: const Icon(Icons.workspace_premium_rounded,
                                  color: Colors.white, size: 25)),
                          const SizedBox(width: 13),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(isPro ? 'Pro plan' : 'Free plan',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        letterSpacing: -.3,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 2),
                                Text(
                                    isPro
                                        ? 'Unlimited analyses'
                                        : '$left ${left == 1 ? 'analysis' : 'analyses'} left ($total free each month)',
                                    style: const TextStyle(
                                        color: Color(0xFFDCE6FF),
                                        fontSize: 12.5)),
                              ])),
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20)),
                              child: Text(isPro ? 'Manage' : 'Upgrade',
                                  style: const TextStyle(
                                      color: Color(0xFF234CCB),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800))),
                        ]),
                        if (!isPro) ...[
                          const SizedBox(height: 16),
                          ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                  value: used,
                                  minHeight: 7,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: .20),
                                  color: Colors.white)),
                        ],
                      ])),
            ])));
  }
}

/// "Ad privacy choices": only shown where the consent form is required
/// (for example the EU and UK), as the rules ask.
class _AdPrivacyRow extends StatefulWidget {
  const _AdPrivacyRow();
  @override
  State<_AdPrivacyRow> createState() => _AdPrivacyRowState();
}

class _AdPrivacyRowState extends State<_AdPrivacyRow> {
  bool required = false;

  @override
  void initState() {
    super.initState();
    AdService.privacyOptionsRequired().then((v) {
      if (mounted) setState(() => required = v);
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    if (!required) return const SizedBox.shrink();
    return Card(
        margin: const EdgeInsets.only(bottom: 9),
        child: ListTile(
            leading: iconChip(Icons.privacy_tip_outlined, blue, size: 40, glyph: 20),
            title: Text('Ad privacy choices',
                style: TextStyle(
                    color: navy, fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: Text('Change your consent for personalized ads',
                style: TextStyle(color: muted, fontSize: 12)),
            onTap: AdService.showPrivacyOptions));
  }
}

/// Language picker: system default, English, Français or العربية.
class _LanguageRow extends StatelessWidget {
  const _LanguageRow();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
      valueListenable: LocaleController.choice,
      builder: (context, choice, _) {
        final name = choice == 'system' ? 'System'.tr : languageNames[choice]!;
        return Card(
            margin: const EdgeInsets.only(bottom: 9),
            child: ListTile(
                leading: iconChip(Icons.language_rounded, blue, size: 40, glyph: 20),
                title: Text('Language',
                    style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
                subtitle: Text(
                    '$name. ${'Scanning cannot read Arabic yet'.tr}',
                    style: TextStyle(color: muted, fontSize: 12)),
                trailing: Text(L10n.language.value.toUpperCase(),
                    style: TextStyle(color: muted, fontSize: 14)),
                onTap: () => showLanguageSheet(context)));
      });
}
