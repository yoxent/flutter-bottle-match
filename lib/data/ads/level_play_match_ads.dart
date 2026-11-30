import 'dart:async';

import 'package:unity_levelplay_mediation/unity_levelplay_mediation.dart';

import '../../core/constants/levelplay_ads.dart';
import '../../domain/ads/match_ads.dart';

/// LevelPlay interstitial for one app session. Banner is not shown for now.
class LevelPlayMatchAds
    implements
        MatchAds,
        LevelPlayInitListener,
        LevelPlayInterstitialAdListener {
  LevelPlayInterstitialAd? _interstitial;
  Completer<void>? _showDone;
  var _starting = false;

  Future<void> start({required bool testAds}) async {
    if (_starting) {
      return;
    }
    _starting = true;
    try {
      if (testAds) {
        await LevelPlay.setAdaptersDebug(true);
      }
      await LevelPlay.init(
        initRequest: LevelPlayInitRequest.builder(LevelPlayAds.appKey).build(),
        initListener: this,
      );
    } catch (_) {
      _starting = false;
    }
  }

  @override
  void onInitSuccess(LevelPlayConfiguration configuration) {
    final interstitial = LevelPlayInterstitialAd(
      adUnitId: LevelPlayAds.interstitialAdUnitId,
    );
    interstitial.setListener(this);
    _interstitial = interstitial;
    unawaited(interstitial.loadAd());
  }

  @override
  void onInitFailed(LevelPlayInitError error) {
    _starting = false;
  }

  @override
  Future<void> showMatchCompletedAd() async {
    final interstitial = _interstitial;
    if (interstitial == null || _showDone != null) {
      return;
    }
    final ready = await _isReady(interstitial);
    if (!ready) {
      return;
    }
    final done = Completer<void>();
    _showDone = done;
    try {
      await interstitial.showAd();
      await done.future.timeout(const Duration(minutes: 2));
    } catch (_) {
      _finishShow();
    }
  }

  Future<bool> _isReady(LevelPlayInterstitialAd interstitial) async {
    try {
      return await interstitial.isAdReady();
    } catch (_) {
      return false;
    }
  }

  void _finishShow() {
    final done = _showDone;
    _showDone = null;
    if (done != null && !done.isCompleted) {
      done.complete();
    }
  }

  void _loadAgain() {
    final interstitial = _interstitial;
    if (interstitial == null) {
      return;
    }
    unawaited(interstitial.loadAd());
  }

  @override
  void onAdLoaded(LevelPlayAdInfo adInfo) {}

  @override
  void onAdLoadFailed(LevelPlayAdError error) {}

  @override
  void onAdInfoChanged(LevelPlayAdInfo adInfo) {}

  @override
  void onAdDisplayed(LevelPlayAdInfo adInfo) {}

  @override
  void onAdDisplayFailed(LevelPlayAdError error, LevelPlayAdInfo adInfo) {
    _finishShow();
    _loadAgain();
  }

  @override
  void onAdClicked(LevelPlayAdInfo adInfo) {}

  @override
  void onAdClosed(LevelPlayAdInfo adInfo) {
    _finishShow();
    _loadAgain();
  }
}
