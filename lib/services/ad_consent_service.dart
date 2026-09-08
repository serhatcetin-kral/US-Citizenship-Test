import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdConsentService {
  AdConsentService._();

  static final AdConsentService instance =
  AdConsentService._();

  final ValueNotifier<bool> canRequestAds =
  ValueNotifier<bool>(false);

  final ValueNotifier<bool> privacyOptionsRequired =
  ValueNotifier<bool>(false);

  bool _mobileAdsStarted = false;

  Future<void> initialize() async {
    final consentInformation =
        ConsentInformation.instance;

    consentInformation.requestConsentInfoUpdate(
      ConsentRequestParameters(),
          () async {
        debugPrint(
          'Consent information updated.',
        );

        await _updateConsentState();

        ConsentForm.loadAndShowConsentFormIfRequired(
              (FormError? error) async {
            if (error != null) {
              debugPrint(
                'Consent form error: '
                    '${error.message}',
              );
            }

            await _updateConsentState();
          },
        );
      },
          (FormError error) async {
        debugPrint(
          'Consent information error: '
              '${error.message}',
        );

        await _updateConsentState();
      },
    );
  }

  Future<void> _updateConsentState() async {
    final consentInformation =
        ConsentInformation.instance;

    final allowed =
    await consentInformation.canRequestAds();

    final privacyStatus =
    await consentInformation
        .getPrivacyOptionsRequirementStatus();

    debugPrint(
      'Can request ads: $allowed',
    );

    debugPrint(
      'Privacy options status: '
          '$privacyStatus',
    );

    canRequestAds.value = allowed;

    privacyOptionsRequired.value =
        privacyStatus ==
            PrivacyOptionsRequirementStatus.required;

    if (allowed) {
      await _startMobileAds();
    }
  }

  Future<void> _startMobileAds() async {
    if (_mobileAdsStarted) {
      return;
    }

    _mobileAdsStarted = true;

    // Keep test device configuration only in debug mode.
    if (kDebugMode) {
      await MobileAds.instance
          .updateRequestConfiguration(
        RequestConfiguration(
          testDeviceIds: [
            '6d810b74ed1179c04e9a72a595dde1f4',
          ],
        ),
      );
    }

    await MobileAds.instance.initialize();

    debugPrint(
      'Google Mobile Ads initialized.',
    );
  }

  Future<void> showPrivacyOptions() async {
    ConsentForm.showPrivacyOptionsForm(
          (FormError? error) async {
        if (error != null) {
          debugPrint(
            'Privacy options error: '
                '${error.message}',
          );
        }

        await _updateConsentState();
      },
    );
  }
}