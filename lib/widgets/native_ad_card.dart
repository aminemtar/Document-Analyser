import 'package:flutter/material.dart' hide Text;
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../config/ad_config.dart';
import '../l10n/tr_text.dart';
import '../services/ad_service.dart';
import '../services/usage_service.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// A native ad styled like a library row. It takes no space until an ad has
/// loaded, is clearly marked "Ad", and is never shown during an ad-free period.
class NativeAdCard extends StatefulWidget {
  const NativeAdCard({super.key});

  @override
  State<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends State<NativeAdCard> {
  NativeAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    AdService.ready.addListener(_load);
    UsageService.adFreeNotifier.addListener(_onAdFreeChanged);
    _load();
  }

  void _onAdFreeChanged() {
    if (UsageService.adFreeNotifier.value) {
      _ad?.dispose();
      _ad = null;
      _loaded = false;
      if (mounted) setState(() {});
    } else {
      _load();
    }
  }

  void _load() {
    if (_ad != null || !AdService.adsAllowed || !AdService.ready.value) return;
    final ad = NativeAd(
      adUnitId: AdConfig.native,
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: AppColors.surface,
        cornerRadius: 16,
        callToActionTextStyle: NativeTemplateTextStyle(
            textColor: Colors.white,
            backgroundColor: blue,
            style: NativeTemplateFontStyle.bold,
            size: 14),
        primaryTextStyle: NativeTemplateTextStyle(
            textColor: navy, style: NativeTemplateFontStyle.bold, size: 14),
        secondaryTextStyle:
            NativeTemplateTextStyle(textColor: muted, size: 12),
      ),
      listener: NativeAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) {
            setState(() {
              _ad = null;
              _loaded = false;
            });
          }
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  void dispose() {
    AdService.ready.removeListener(_load);
    UsageService.adFreeNotifier.removeListener(_onAdFreeChanged);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: cardDecoration(radius: 20),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 90, maxHeight: 120),
            child: AdWidget(ad: ad)),
        // The label required to tell an ad from content.
        PositionedDirectional(
            end: 8,
            top: 6,
            child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: .9),
                    borderRadius: BorderRadius.circular(6)),
                child: Text('Ad',
                    style: TextStyle(
                        color: muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w800)))),
      ]),
    );
  }
}
}
