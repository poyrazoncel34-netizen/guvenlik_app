import '../services/android_intent_service.dart';

class EmergencyNumberValidator {
  EmergencyNumberValidator._();

  static const int minUserContactDigits = 7;
  static const int maxUserContactDigits = 15;

  static bool isUserContactPhoneNumber(String number) {
    return normalizedCallableTargetOrNull(number) != null;
  }

  /// A target is callable ONLY when it is a real user contact phone number.
  /// Official emergency short codes (112 etc.) are never synthesized, coerced,
  /// or accepted as an auto-dial target by the app.
  static bool isCallableEmergencyTarget(String number) {
    return isUserContactPhoneNumber(number);
  }

  /// The explicitly selected primary's number when it is callable, else null.
  /// Never falls back to list order (wrong-person dispatch).
  static String? callablePrimaryOrNull(String? candidate) =>
      candidate != null && isCallableEmergencyTarget(candidate)
      ? candidate
      : null;

  static String? normalizedCallableTargetOrNull(String number) {
    return AndroidIntentService.normalizedCallableOrNull(number);
  }

  /// Contact-book formatting removed and nothing else; see
  /// [AndroidIntentService.sanitizeContactInput].
  static String sanitizeContactInput(String raw) {
    return AndroidIntentService.sanitizeContactInput(raw);
  }

  /// The single boundary for a number the user typed or picked: sanitized,
  /// then held to the same rule as the dispatch path. The contacts page and
  /// onboarding both store exactly what this returns.
  static String? normalizedContactInputOrNull(String raw) {
    return AndroidIntentService.normalizedContactInputOrNull(raw);
  }
}
