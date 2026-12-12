import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The steps between installing KoruBeni and paying for it, in order.
///
/// Names are wire values: they are what the data export shows, so renaming
/// one splits its history in two.
enum FunnelStep {
  firstOpen('first_open'),
  onboardingCompleted('onboarding_completed'),
  rehearsalCompleted('rehearsal_completed'),
  paywallViewed('paywall_viewed'),
  purchaseStarted('purchase_started'),
  purchaseCompleted('purchase_completed');

  const FunnelStep(this.wireName);
  final String wireName;
}

/// Device-local funnel counters (2026-12-12).
///
/// KoruBeni has no backend and no analytics SDK by design, so the question
/// "where do people stop before paying?" had no answer at all. This keeps the
/// smallest record that answers it, ON THE DEVICE ONLY:
///
///  - per step: the calendar day it was first reached and how many times;
///  - nothing else: no contact, location, PIN, session or identifier.
///
/// Nothing here is sent anywhere. The record is part of the user's own data
/// export (so a closed-test tester can share it by choice) and is erased with
/// every other preference by the local data reset. RevenueCat already counts
/// trials and purchases on its side; these counters add the steps before the
/// paywall that RevenueCat cannot see.
///
/// Every method is best effort: a failing preference store must never break
/// onboarding, a rehearsal or a purchase.
class FunnelMetricsService {
  FunnelMetricsService({
    Future<SharedPreferences> Function()? preferencesLoader,
    DateTime Function()? clock,
  }) : _preferencesLoader = preferencesLoader ?? SharedPreferences.getInstance,
       _clock = clock ?? DateTime.now;

  static final FunnelMetricsService instance = FunnelMetricsService();

  static const String prefKey = 'funnel_metrics_v1';

  final Future<SharedPreferences> Function() _preferencesLoader;
  final DateTime Function() _clock;

  /// Records one occurrence of [step]. Never throws.
  Future<void> record(FunnelStep step) async {
    try {
      final prefs = await _preferencesLoader();
      final data = _decode(prefs.getString(prefKey));
      final entry = Map<String, Object?>.from(
        (data[step.wireName] as Map?) ?? const <String, Object?>{},
      );
      entry['first'] ??= _day(_clock());
      entry['count'] = ((entry['count'] as num?)?.toInt() ?? 0) + 1;
      data[step.wireName] = entry;
      await prefs.setString(prefKey, jsonEncode(data));
    } catch (error) {
      debugPrint('FunnelMetricsService: record failed: $error');
    }
  }

  /// Records [step] only if it was never reached before (e.g. first open).
  Future<void> recordOnce(FunnelStep step) async {
    try {
      final prefs = await _preferencesLoader();
      if (_decode(prefs.getString(prefKey)).containsKey(step.wireName)) return;
    } catch (_) {
      return;
    }
    await record(step);
  }

  /// The record for the data export: `{step: {first: YYYY-MM-DD, count: n}}`
  /// in funnel order, steps never reached left out. Never throws.
  Future<Map<String, Object?>> snapshot() async {
    try {
      final prefs = await _preferencesLoader();
      final data = _decode(prefs.getString(prefKey));
      return <String, Object?>{
        for (final step in FunnelStep.values)
          if (data[step.wireName] is Map) step.wireName: data[step.wireName],
      };
    } catch (_) {
      return const <String, Object?>{};
    }
  }

  static Map<String, Object?> _decode(String? raw) {
    if (raw == null || raw.isEmpty) return <String, Object?>{};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map
          ? Map<String, Object?>.from(decoded)
          : <String, Object?>{};
    } on FormatException {
      return <String, Object?>{};
    }
  }

  /// Day precision on purpose: enough to read a funnel, too coarse to
  /// reconstruct when someone used a safety feature.
  static String _day(DateTime at) =>
      '${at.year.toString().padLeft(4, '0')}-'
      '${at.month.toString().padLeft(2, '0')}-'
      '${at.day.toString().padLeft(2, '0')}';
}
