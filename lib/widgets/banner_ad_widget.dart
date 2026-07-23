import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../services/ad_helper.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _failedToLoad = false;

  @override
  void initState() {
    super.initState();

    debugPrint('BANNER WIDGET STARTED');
    debugPrint('Ad Unit: ${AdHelper.bannerAdUnitId}');

    _loadBanner();
  }

  void _loadBanner() {
    final bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          debugPrint('Banner advertisement loaded.');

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
          debugPrint(
            'REAL BANNER FAILED: '
                'code=${error.code}, '
                'domain=${error.domain}, '
                'message=${error.message}',
          );

          ad.dispose();

          if (mounted) {
            setState(() {
              _failedToLoad = true;
            });
          }
        },
      ),
    );

    bannerAd.load();
  }

  @override
  void dispose() {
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
      return SizedBox(
        width: double.infinity,
        height: AdSize.banner.height.toDouble(),
        child: const Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: bannerAd.size.height.toDouble(),
      child: Center(
        child: SizedBox(
          width: bannerAd.size.width.toDouble(),
          height: bannerAd.size.height.toDouble(),
          child: AdWidget(ad: bannerAd),
        ),
      ),
    );
  }
}