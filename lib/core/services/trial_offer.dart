import 'package:easy_localization/easy_localization.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// A free trial that Google Play is offering this user on a plan.
///
/// The trial itself is set up in Play Console, not in code. Play only returns
/// an offer the user is still eligible for, and RevenueCat puts it on the
/// product's default option, which is what a purchase uses. So when there is
/// no trial in the Console, or the user already used it, this is null and the
/// paywall looks exactly as before.
class TrialOffer {
  const TrialOffer({required this.count, required this.unit});

  final int count;
  final PeriodUnit unit;

  /// The free phase of [product]'s default option, or null when there is
  /// none or its length cannot be stated plainly.
  static TrialOffer? fromProduct(StoreProduct product) {
    final phase = product.defaultOption?.freePhase;
    final period = phase?.billingPeriod;
    if (phase == null || period == null) return null;
    if (period.value <= 0 || period.unit == PeriodUnit.unknown) return null;
    final cycles = phase.billingCycleCount ?? 1;
    if (cycles <= 0) return null;
    final count = period.value * cycles;
    // "1 week" reads better as "7 days", which is how trials are sold.
    if (period.unit == PeriodUnit.week) {
      return TrialOffer(count: count * 7, unit: PeriodUnit.day);
    }
    return TrialOffer(count: count, unit: period.unit);
  }

  /// "7 gün", "1 ay" and so on.
  String lengthText() {
    final key = switch (unit) {
      PeriodUnit.day => 'subscription_trial_period_day',
      PeriodUnit.week => 'subscription_trial_period_week',
      PeriodUnit.month => 'subscription_trial_period_month',
      PeriodUnit.year => 'subscription_trial_period_year',
      PeriodUnit.unknown => 'subscription_trial_period_day',
    };
    return key.tr(namedArgs: {'count': '$count'});
  }

  /// The line under the plan's price: how long it is free and how to avoid
  /// being charged.
  String disclosureText() =>
      'subscription_trial_line'.tr(namedArgs: {'period': lengthText()});
}
