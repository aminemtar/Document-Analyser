import 'package:flutter/material.dart' hide Text;
import '../l10n/tr_text.dart';
import '../models/attention.dart';
import '../models/doc_item.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Home card listing upcoming dates and high risks found in analyzed
/// documents. Renders nothing when there is nothing to flag.
class AttentionCard extends StatelessWidget {
  final List<DocItem> docs;
  final ValueChanged<DocItem> onOpen;
  const AttentionCard({super.key, required this.docs, required this.onOpen});

  String _when(DateTime day, DateTime today) {
    final days = day.difference(today).inDays;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    return 'In $days days';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final items = collectAttention(docs, now);
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      decoration: cardDecoration(radius: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          iconChip(Icons.notifications_active_rounded, blue,
              size: 38, glyph: 19),
          const SizedBox(width: 11),
          Expanded(
              child: Text('Needs attention',
                  style: TextStyle(
                      color: navy,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.3))),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(20)),
              child: Text('${items.length}',
                  style: TextStyle(
                      color: AppColors.danger,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800))),
        ]),
        const SizedBox(height: 12),
        ...items.take(4).map((item) {
          final dated = item.when != null;
          final days = dated ? item.when!.difference(today).inDays : 99;
          // Urgency colours the row: today red, tomorrow amber, later blue.
          final color = !dated || days <= 0
              ? AppColors.danger
              : days == 1
                  ? AppColors.warning
                  : blue;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: color.withValues(alpha: AppPalette.dark ? .10 : .06),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onOpen(item.doc),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 6, 10),
                  child: Row(children: [
                    iconChip(
                        dated
                            ? Icons.event_rounded
                            : Icons.warning_amber_rounded,
                        color,
                        size: 36,
                        glyph: 18),
                    const SizedBox(width: 11),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: navy,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(item.doc.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: muted, fontSize: 12)),
                        ])),
                    const SizedBox(width: 8),
                    Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                            color: color.withValues(alpha: .16),
                            borderRadius: BorderRadius.circular(20)),
                        child: Text(
                            dated ? _when(item.when!, today) : 'High risk',
                            style: TextStyle(
                                color: color,
                                fontSize: 11,
                                fontWeight: FontWeight.w800))),
                    forwardChevron(context, size: 18),
                  ]),
                ),
              ),
            ),
          );
        }),
        if (items.length > 4)
          Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 4),
              child: Text('+${items.length - 4} more in your analyses',
                  style: TextStyle(color: muted, fontSize: 12))),
      ]),
    );
  }
}
