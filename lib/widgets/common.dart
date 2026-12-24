import 'package:flutter/material.dart' hide Text;
import '../l10n/tr_text.dart';
import '../models/attention.dart';
import '../models/doc_item.dart';
import '../theme/app_theme.dart';
import 'motion.dart';

/// The one card surface used across the app: a hairline border, a soft
/// layered shadow in light mode, and a faint top highlight in dark mode, so
/// cards feel raised in both themes instead of flat boxes.
BoxDecoration cardDecoration(
    {double radius = 22, Color? color, bool shadow = true}) {
  final base = color ?? AppColors.surface;
  final dark = AppPalette.dark;
  return BoxDecoration(
    color: dark ? null : base,
    gradient: dark
        ? LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(Colors.white.withValues(alpha: .045), base),
              base
            ])
        : null,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
        color: AppColors.border.withValues(alpha: dark ? .9 : .55)),
    boxShadow: shadow && !dark
        ? [
            BoxShadow(
                color: const Color(0xFF1B2B5B).withValues(alpha: .06),
                blurRadius: 16,
                offset: const Offset(0, 6)),
            BoxShadow(
                color: const Color(0xFF1B2B5B).withValues(alpha: .03),
                blurRadius: 2,
                offset: const Offset(0, 1)),
          ]
        : null,
  );
}

/// A rounded square icon with a soft gradient of [color].
Widget iconChip(IconData icon, Color color, {double size = 40, double glyph = 20}) =>
    Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: AppPalette.dark ? .28 : .20),
                  color.withValues(alpha: AppPalette.dark ? .12 : .08),
                ]),
            borderRadius: BorderRadius.circular(size * .34)),
        child: Icon(icon, color: color, size: glyph));

/// Arrow that points forward in both left-to-right and right-to-left layouts.
Widget forwardChevron(BuildContext context, {double size = 20}) => Icon(
    Directionality.of(context) == TextDirection.rtl
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded,
    color: muted,
    size: size);

/// Same hue as [docTypeColor], darkened in light mode so the small type label
/// passes contrast on its tinted badge.
Color docTypeLabelColor(String type) {
  final base = docTypeColor(type);
  if (AppPalette.dark) return base;
  final hsl = HSLColor.fromColor(base);
  return hsl.withLightness((hsl.lightness - .16).clamp(0.0, 1.0)).toColor();
}

/// The colour that goes with a file type, so a list can be scanned by eye.
Color docTypeColor(String type) {
  switch (type.toUpperCase()) {
    case 'PDF':
      return const Color(0xFFE65E68);
    case 'DOC':
    case 'DOCX':
      return const Color(0xFF3F74F0);
    case 'RTF':
      return const Color(0xFF8B5CF6);
    case 'TXT':
      return const Color(0xFF64748B);
    case 'JPG':
    case 'JPEG':
    case 'PNG':
    case 'SCAN':
      return const Color(0xFF0FA3A3);
    default:
      return const Color(0xFF3F74F0);
  }
}

class PageBody extends StatelessWidget {
  final Widget child;
  const PageBody({super.key, required this.child});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        child: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: child)),
      );
}

Widget heading(String title, String subtitle, {Widget? trailing}) => Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: navy,
                  letterSpacing: -0.8)),
          const SizedBox(height: 5),
          Text(subtitle, style: TextStyle(fontSize: 13, color: muted)),
        ])),
        if (trailing != null) trailing,
      ],
    );

Widget sectionTitle(String title, {String? action, VoidCallback? onTap}) =>
    Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 13),
      child: Row(children: [
        Expanded(
            child: Text(title,
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800, color: navy))),
        if (action != null)
          TextButton(
              onPressed: onTap,
              child: Text(action,
                  style: TextStyle(
                      color: blue, fontWeight: FontWeight.w700))),
      ]),
    );

class StatCard extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color tint, color;
  const StatCard(
      {super.key,
      required this.icon,
      required this.value,
      required this.label,
      required this.tint,
      required this.color});
  @override
  Widget build(BuildContext context) => Container(
      clipBehavior: Clip.antiAlias,
      decoration: cardDecoration(radius: 22),
      child: Stack(children: [
        // Oversized, faint icon in the corner: depth without extra noise.
        PositionedDirectional(
            end: -10,
            bottom: -14,
            child: Icon(icon,
                size: 78, color: color.withValues(alpha: .07))),
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 15),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  iconChip(icon, color, size: 38, glyph: 19),
                  const SizedBox(height: 14),
                  Builder(builder: (context) {
                    final style = TextStyle(
                        fontSize: 30,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        color: navy);
                    final number = int.tryParse(value);
                    return number == null
                        ? Text(value, style: style)
                        : CountUp(value: number, style: style);
                  }),
                  const SizedBox(height: 5),
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: muted)),
                ])),
      ]));
}

class ActionTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const ActionTile(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap});
  @override
  Widget build(BuildContext context) => PressScale(
      child: Container(
      decoration: cardDecoration(radius: 22),
      child: Material(
          type: MaterialType.transparency,
          child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(22),
              child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(children: [
                          iconChip(icon, blue, size: 42, glyph: 21),
                          const Spacer(),
                          Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.surfaceTint),
                              child: Icon(
                                  Directionality.of(context) ==
                                          TextDirection.rtl
                                      ? Icons.north_west_rounded
                                      : Icons.north_east_rounded,
                                  size: 15,
                                  color: blue)),
                        ]),
                        const SizedBox(height: 14),
                        Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.2,
                                color: navy)),
                        const SizedBox(height: 3),
                        Text(subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: muted)),
                      ]))))));
}

class DocumentTile extends StatelessWidget {
  final DocItem doc;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  const DocumentTile(
      {super.key, required this.doc, this.onTap, this.onLongPress});
  @override
  Widget build(BuildContext context) {
    final color = docTypeColor(doc.type);
    final analyzed = doc.status == 'Analyzed';
    final statusColor = analyzed ? AppColors.success : AppColors.warning;
    final risks = highRiskCount(doc);
    return PressScale(
        child: Container(
        margin: const EdgeInsets.only(bottom: 11),
        decoration: cardDecoration(radius: 20),
        child: Material(
            type: MaterialType.transparency,
            child: InkWell(
                onTap: onTap,
                onLongPress: onLongPress,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      // File badge: tinted by type, with the type as a label.
                      Container(
                          width: 50,
                          height: 56,
                          decoration: BoxDecoration(
                              gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    color.withValues(alpha: .24),
                                    color.withValues(alpha: .09),
                                  ]),
                              borderRadius: BorderRadius.circular(15)),
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.description_rounded,
                                    color: color, size: 22),
                                const SizedBox(height: 2),
                                Text(doc.type,
                                    style: TextStyle(
                                        fontSize: 11,
                                        letterSpacing: .4,
                                        fontWeight: FontWeight.w900,
                                        color: docTypeLabelColor(doc.type))),
                              ])),
                      const SizedBox(width: 13),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(doc.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -.2,
                                    color: navy)),
                            const SizedBox(height: 3),
                            Text('${doc.size}  ·  ${doc.date}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12, color: muted)),
                            const SizedBox(height: 8),
                            Row(children: [
                              Flexible(
                                  child: _Pill(
                                      label: doc.status,
                                      color: statusColor,
                                      dot: true)),
                              if (risks > 0) ...[
                                const SizedBox(width: 6),
                                _Pill(
                                    label: '$risks high risk',
                                    color: AppColors.danger,
                                    icon: Icons.warning_amber_rounded),
                              ],
                            ]),
                          ])),
                      const SizedBox(width: 4),
                      forwardChevron(context),
                    ]))))));
  }
}

/// Small rounded label: a status dot or icon plus text, tinted with [color].
class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  final bool dot;
  final IconData? icon;
  const _Pill(
      {required this.label, required this.color, this.dot = false, this.icon});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
          color: color.withValues(alpha: AppPalette.dark ? .16 : .11),
          borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (dot)
          Container(
              width: 6,
              height: 6,
              margin: const EdgeInsetsDirectional.only(end: 5),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        if (icon != null)
          Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: Icon(icon, size: 12, color: color)),
        Flexible(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color))),
      ]));
}

class MiniMetric extends StatelessWidget {
  final String value, label;
  const MiniMetric({super.key, required this.value, required this.label});
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value,
            style: TextStyle(
                color: blue, fontSize: 19, fontWeight: FontWeight.w800)),
        Text(label, style: TextStyle(color: muted, fontSize: 12))
      ]);
}

class DetailLine extends StatelessWidget {
  final String label, value;
  const DetailLine({super.key, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
            width: 112,
            child: Text(label,
                style: TextStyle(color: muted, fontSize: 13))),
        Expanded(
            child: Text(value,
                style: TextStyle(
                    color: navy, fontWeight: FontWeight.w600, fontSize: 13)))
      ]));
}

class RiskLine extends StatelessWidget {
  final String level, title, detail;
  final Color color;
  const RiskLine(
      {super.key,
      required this.level,
      required this.title,
      required this.detail,
      required this.color});
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(19, 13, 13, 13),
            child: SizedBox(
                width: double.infinity,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                              color: color.withValues(alpha: .14),
                              borderRadius: BorderRadius.circular(20)),
                          child: Text(level.toUpperCase(),
                              style: TextStyle(
                                  fontSize: 11,
                                  letterSpacing: .8,
                                  fontWeight: FontWeight.w900,
                                  color: color))),
                      const SizedBox(height: 8),
                      Text(title,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: navy)),
                      if (detail.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(detail,
                            style: TextStyle(
                                fontSize: 12.5, color: muted, height: 1.5)),
                      ],
                    ]))),
        PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            child: Container(width: 5, color: color)),
      ]));
}

class CategoryBar extends StatelessWidget {
  final String label, count;
  final double value;
  final Color color;
  const CategoryBar(
      {super.key,
      required this.label,
      required this.value,
      required this.count,
      required this.color});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(children: [
        Row(children: [
          Expanded(
              child: Text(label,
                  style: TextStyle(
                      color: navy, fontWeight: FontWeight.w700, fontSize: 13))),
          Text(count, style: TextStyle(color: muted, fontSize: 12))
        ]),
        const SizedBox(height: 8),
        ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: AppColors.surface,
                color: color))
      ]));
}

class SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final String? trailing;
  const SettingsRow(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle,
      this.trailing});
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: cardDecoration(radius: 20),
      child: Row(children: [
        iconChip(icon, blue, size: 40, glyph: 20),
        const SizedBox(width: 13),
        Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  letterSpacing: -.2)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(color: muted, fontSize: 12)),
        ])),
        if (trailing != null)
          Text(trailing!, style: TextStyle(color: muted, fontSize: 13))
        else
          forwardChevron(context),
      ]));
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle});
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 24),
      decoration: cardDecoration(radius: 26),
      child: Column(children: [
        // Icon on two soft halos.
        Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: blue.withValues(alpha: .06)),
            child: Center(
                child: Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: blue.withValues(alpha: .10)),
                    child: Center(
                        child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.surface,
                                boxShadow: [
                                  BoxShadow(
                                      color: blue.withValues(alpha: .25),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6))
                                ]),
                            child: Icon(icon, size: 26, color: blue)))))),
        const SizedBox(height: 18),
        Text(title,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w800,
                fontSize: 17,
                letterSpacing: -.3)),
        const SizedBox(height: 7),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 13, height: 1.55))
      ]));
}

