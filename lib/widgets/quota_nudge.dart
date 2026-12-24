import 'package:flutter/material.dart' hide Text;
import '../l10n/tr_text.dart';
import '../screens/more_analyses_page.dart';
import '../services/ad_service.dart';
import '../services/usage_service.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Shown on Home when the free analyses are almost gone: the best moment to
/// offer a rewarded ad, because the user has just seen the value and is about
/// to hit the limit. Hidden otherwise, and when no ad can be shown.
class QuotaNudge extends StatefulWidget {
  const QuotaNudge({super.key});

  @override
  State<QuotaNudge> createState() => _QuotaNudgeState();
}

class _QuotaNudgeState extends State<QuotaNudge> {
  int? remaining;

  @override
  void initState() {
    super.initState();
    AdService.rewardedReady.addListener(_refresh);
    _refresh();
  }

  Future<void> _refresh() async {
    final value = await UsageService.remaining();
    if (mounted) setState(() => remaining = value);
  }

  @override
  void dispose() {
    AdService.rewardedReady.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = remaining;
    if (left == null || left > 1 || !AdService.rewardedReady.value) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.all(15),
      decoration: cardDecoration(radius: 22, color: AppColors.surfaceTint)
          .copyWith(
              border: Border.all(color: blue.withValues(alpha: .30))),
      child: Row(children: [
        iconChip(Icons.play_circle_fill_rounded, blue, size: 44, glyph: 24),
        const SizedBox(width: 13),
        Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(left == 0 ? 'No free analyses left' : 'Only 1 free analysis left',
              style: TextStyle(
                  color: navy,
                  fontSize: 15,
                  letterSpacing: -.2,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text('Watch a short ad to get more.',
              style: TextStyle(color: muted, fontSize: 12.5)),
        ])),
        const SizedBox(width: 8),
        FilledButton(
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const MoreAnalysesPage()));
              _refresh();
            },
            style: FilledButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
            child: Text('Get more')),
      ]),
    );
  }
}
