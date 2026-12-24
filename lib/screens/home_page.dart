import 'package:flutter/material.dart' hide Text;
import '../l10n/tr_text.dart';
import '../models/doc_item.dart';
import '../theme/app_theme.dart';
import '../models/attention.dart';
import '../widgets/attention_card.dart';
import '../widgets/quota_nudge.dart';
import '../widgets/motion.dart';
import '../widgets/common.dart';

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning';
  if (hour < 18) return 'Good afternoon';
  return 'Good evening';
}

class HomePage extends StatelessWidget {
  final List<DocItem> docs;
  final VoidCallback onUpload;
  final VoidCallback onSample;
  final ValueChanged<int> onNavigate;
  final ValueChanged<DocItem> onOpen;
  const HomePage(
      {super.key,
      required this.docs,
      required this.onUpload,
      required this.onSample,
      required this.onNavigate,
      required this.onOpen});

  @override
  Widget build(BuildContext context) => PageBody(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        heading('${_greeting()} 👋', 'Your documents, understood in seconds.'),
        const SizedBox(height: 22),
        _hero(context),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
              child: StatCard(
                  icon: Icons.folder_copy_rounded,
                  value: '${docs.length}',
                  label: 'Documents',
                  tint: AppColors.surfaceTint,
                  color: blue)),
          const SizedBox(width: 10),
              Expanded(
              child: StatCard(
                  icon: Icons.check_circle_rounded,
                  value: '${docs.where((d) => d.analysisJson != null).length}',
                  label: 'Analyzed',
                  tint: AppColors.surfaceTint,
                  color: blue)),
        ]),
        const QuotaNudge(),
        AttentionCard(docs: docs, onOpen: onOpen),
        sectionTitle('Recent documents',
            action: 'View all', onTap: () => onNavigate(1)),
        if (docs.isEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Your imported files will appear here.',
              style: TextStyle(color: muted, fontSize: 13)),
          )
        else
          ...docs.take(3).map((d) =>
              DocumentTile(doc: d, onTap: () => onOpen(d))),
        sectionTitle('Explore your workspace'),
        // Rows sized by their content (not a fixed aspect ratio), so tiles
        // grow with long subtitles, small screens and large text settings.
        _tileRow(
            ActionTile(
                icon: Icons.auto_awesome,
                title: 'Ask your documents',
                subtitle: 'Get instant answers',
                onTap: () => onNavigate(3)),
            ActionTile(
                icon: Icons.compare_arrows_rounded,
                title: 'Compare files',
                subtitle: 'Find what changed',
                onTap: () => onNavigate(5))),
        const SizedBox(height: 11),
        _tileRow(
            ActionTile(
                icon: Icons.insights_rounded,
                title: 'Insights',
                subtitle: 'See key patterns',
                onTap: () => onNavigate(4)),
            ActionTile(
                icon: Icons.shield_outlined,
                title: 'Risk review',
                subtitle: 'Spot key clauses',
                onTap: () => onNavigate(2))),
      ]));

  /// The hero adapts to the user:
  /// - no documents yet: upload, or try the built-in sample,
  /// - a deadline coming up: how many days are left, and a way to open it,
  /// - otherwise: pick up the latest document.
  Widget _hero(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final next = collectAttention(docs, now)
        .where((item) => item.when != null)
        .firstOrNull;
    final String eyebrow, title, subtitle;
    final String primaryLabel;
    final IconData primaryIcon;
    final VoidCallback primary;
    String? secondaryLabel;
    VoidCallback? secondary;
    int? days;
    if (docs.isEmpty) {
      eyebrow = 'YOUR AI DOCUMENT WORKSPACE';
      title = 'Make sense of every document.';
      subtitle = 'Summarize, discover key details and spot risks with AI.';
      primaryLabel = 'Upload a document';
      primaryIcon = Icons.upload_file_rounded;
      primary = onUpload;
      secondaryLabel = 'Try a sample';
      secondary = onSample;
    } else if (next != null) {
      days = next.when!.difference(today).inDays;
      eyebrow = 'NEXT DEADLINE';
      title = next.title;
      subtitle = next.doc.name;
      primaryLabel = 'Open document';
      primaryIcon = Icons.arrow_forward_rounded;
      primary = () => onOpen(next.doc);
      secondaryLabel = 'Upload a document';
      secondary = onUpload;
    } else {
      final last = docs.first;
      eyebrow = 'CONTINUE WHERE YOU LEFT OFF';
      title = last.name;
      subtitle = '${last.status} · ${last.date}';
      primaryLabel = 'Open document';
      primaryIcon = Icons.arrow_forward_rounded;
      primary = () => onOpen(last);
      secondaryLabel = 'Upload a document';
      secondary = onUpload;
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppColors.heroGradient),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
              color: blue.withValues(alpha: .18),
              blurRadius: 25,
              offset: const Offset(0, 12))
        ],
      ),
      child: Stack(children: [
        PositionedDirectional(
            end: -15,
            top: -25,
            child: Icon(Icons.auto_awesome_rounded,
                size: 150, color: Colors.white.withValues(alpha: .08))),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(30)),
              child: Text(eyebrow,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w800))),
          const SizedBox(height: 18),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              Text(title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      height: 1.14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.8)),
              const SizedBox(height: 8),
              Text(subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: .85),
                      fontSize: 14,
                      height: 1.5)),
            ])),
            if (days != null) ...[
              const SizedBox(width: 14),
              Container(
                  width: 74,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .16),
                      borderRadius: BorderRadius.circular(18)),
                  child: Column(children: [
                    CountUp(
                        value: days < 0 ? 0 : days,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            height: 1,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(days <= 0 ? 'Today' : days == 1 ? 'day' : 'days',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700)),
                  ])),
            ],
          ]),
          const SizedBox(height: 20),
          Wrap(spacing: 10, runSpacing: 10, children: [
            FilledButton.icon(
                onPressed: primary,
                icon: Icon(primaryIcon, size: 18),
                label: Text(primaryLabel),
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF234CCB),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 13))),
            if (secondaryLabel != null)
              OutlinedButton(
                  onPressed: secondary,
                  style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: .55)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 13)),
                  child: Text(secondaryLabel)),
          ]),
        ]),
      ]),
    );
  }

  /// Two tiles side by side. Tile text is single-line, so both tiles always
  /// have the same height without measuring them (IntrinsicHeight
  /// under-measured wrapped text and overflowed).
  Widget _tileRow(Widget left, Widget right) => Row(children: [
        Expanded(child: left),
        const SizedBox(width: 11),
        Expanded(child: right),
      ]);
}
