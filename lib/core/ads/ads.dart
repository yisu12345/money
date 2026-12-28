import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

enum Placement { home, ledgers }

class AdConfig {
  static const enabled = bool.fromEnvironment(
    'ADS_ENABLED',
    defaultValue: true,
  );
  static const placements = {Placement.home, Placement.ledgers};
  static const delay = Duration(seconds: 2);
  static String get bannerId => Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/9214589741'
      : 'ca-app-pub-3940256099942544/2435281174';
}

final ads = ChangeNotifierProvider<AdService>((ref) => AdService());

class AdService extends ChangeNotifier {
  bool ready = false;
  bool privacyRequired = false;
  bool _started = false;
  bool _disposed = false;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  final _consent = ConsentInformation.instance;

  Future<void> start() async {
    if (_started || !AdConfig.enabled) return;
    _started = true;
    try {
      _consent.requestConsentInfoUpdate(ConsentRequestParameters(), () async {
        try {
          await ConsentForm.loadAndShowConsentFormIfRequired(
            (error) => _refresh(),
          );
        } on PlatformException {
          await _refresh();
        }
      }, (error) => _refresh());
    } on PlatformException {
      _started = false;
    }
  }

  Future<void> _refresh() async {
    try {
      privacyRequired =
          await _consent.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      if (await _consent.canRequestAds()) {
        await MobileAds.instance.initialize();
        ready = true;
      }
    } on PlatformException {
      ready = false;
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> privacy() async {
    ready = false;
    if (!_disposed) notifyListeners();
    try {
      await ConsentForm.showPrivacyOptionsForm((error) => _refresh());
    } on PlatformException {
      await _refresh();
    }
  }
}

class LedgerBanner extends ConsumerWidget {
  const LedgerBanner(this.placement, {super.key});
  final Placement placement;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!AdConfig.placements.contains(placement) ||
        !ref.watch(ads).ready ||
        ModalRoute.isCurrentOf(context) == false) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.floor();
        return _Banner(key: ValueKey((placement, width)), width: width);
      },
    );
  }
}

class _Banner extends StatefulWidget {
  const _Banner({required this.width, super.key});
  final int width;
  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> {
  Timer? timer;
  BannerAd? banner;
  bool loaded = false;
  @override
  void initState() {
    super.initState();
    timer = Timer(AdConfig.delay, load);
  }

  Future<void> load() async {
    try {
      final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(
        widget.width,
      );
      if (!mounted || size == null) return;
      banner = BannerAd(
        adUnitId: AdConfig.bannerId,
        size: size,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (mounted) setState(() => loaded = true);
          },
          onAdFailedToLoad: (ad, error) {
            if (banner == ad) {
              banner = null;
              ad.dispose();
            }
          },
        ),
      );
      await banner!.load();
    } on PlatformException {
      banner?.dispose();
      banner = null;
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = banner;
    if (!loaded || ad == null) return const SizedBox.shrink();
    return Center(
      heightFactor: 1,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
