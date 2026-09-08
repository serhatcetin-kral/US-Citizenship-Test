import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../services/ad_helper.dart';
import '../services/ad_consent_service.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() =>
      _BannerAdWidgetState();
}

class _BannerAdWidgetState
    extends State<BannerAdWidget> {
  BannerAd? _bannerAd;

  bool _failedToLoad = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    debugPrint('BANNER WIDGET STARTED');
    debugPrint(
      'Ad Unit: ${AdHelper.bannerAdUnitId}',
    );

    AdConsentService.instance.canRequestAds
        .addListener(_onConsentChanged);

    _onConsentChanged();
  }

  void _onConsentChanged() {
    final allowed =
        AdConsentService.instance.canRequestAds.value;

    debugPrint(
      'Banner consent changed: $allowed',
    );

    if (allowed) {
      _loadBanner();
    }
  }

  void _loadBanner() {
    if (_isLoading || _bannerAd != null) {
      return;
    }

    _isLoading = true;

    final bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          debugPrint(
            'Banner advertisement loaded.',
          );

          _isLoading = false;

          if (!mounted) {
            ad.dispose();
            return;
          }

          setState(() {
            _bannerAd = ad as BannerAd;
            _failedToLoad = false;
          });
        },
        onAdFailedToLoad: (ad, error) {
          _isLoading = false;

          debugPrint(
            'BANNER FAILED: '
                'code=${error.code}, '
                'domain=${error.domain}, '
                'message=${error.message}',
          );

          ad.dispose();

          if (!mounted) {
            return;
          }

          setState(() {
            _failedToLoad = true;
          });
        },
      ),
    );

    bannerAd.load();
  }

  @override
  void dispose() {
    AdConsentService.instance.canRequestAds
        .removeListener(_onConsentChanged);

    _bannerAd?.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bannerAd = _bannerAd;

    if (_failedToLoad) {
      return Container(
        width: double.infinity,
        height: 50,
        alignment: Alignment.center,
        color: Colors.grey.shade200,
        child: const Text(
          'Advertisement unavailable',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
      );
    }

    if (bannerAd == null) {
      return const SizedBox(
        height: 50,
      );
    }

    return SizedBox(
      width: double.infinity,
      height: bannerAd.size.height.toDouble(),
      child: Center(
        child: SizedBox(
          width: bannerAd.size.width.toDouble(),
          height: bannerAd.size.height.toDouble(),
          child: AdWidget(
            ad: bannerAd,
          ),
        ),
      ),
    );
  }
}