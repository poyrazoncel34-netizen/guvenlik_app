import 'dart:io';

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_constants.dart';

class AndroidIntentService {
  AndroidIntentService._();

  static const MethodChannel _channel = MethodChannel(
    'com.poyrazoncel.korubeni/android_intents',
  );

  static String normalizePhoneNumber(String raw) {
    final normalized = raw.trim().replaceAll(RegExp(r'[^\d+]'), '');
    if (normalized.startsWith('+')) {
      return '+${normalized.substring(1).replaceAll('+', '')}';
    }
    return normalized.replaceAll('+', '');
  }

  /// Returns one canonical callable target, or null when [raw] contains URI
  /// syntax, dial-string commands, extensions, control characters, Unicode
  /// numerals, a misplaced `+`, or a non-phone length.
  static String? normalizedCallableOrNull(String raw) {
    var sawDigit = false;
    var sawPlus = false;
    const safeFormatting = <String>{' ', '-', '(', ')', '.'};

    for (final rune in raw.runes) {
      final character = String.fromCharCode(rune);
      final isAsciiDigit = rune >= 0x30 && rune <= 0x39;
      if (isAsciiDigit) {
        sawDigit = true;
      } else if (character == '+') {
        if (sawDigit || sawPlus) return null;
        sawPlus = true;
      } else if (!safeFormatting.contains(character)) {
        return null;
      }
    }

    final normalized = normalizePhoneNumber(raw);
    final digits = normalized.startsWith('+')
        ? normalized.substring(1)
        : normalized;
    if (digits.length < 7 || digits.length > 15) return null;
    if (!RegExp(r'^[0-9]+$').hasMatch(digits)) return null;
    return normalized;
  }

  /// Removes the formatting noise contact books carry -- no-break and other
  /// Unicode spaces, bidi marks, zero-width characters, '/', tabs, fullwidth
  /// forms -- WITHOUT widening what is callable: the result still goes
  /// through [normalizedCallableOrNull], which keeps rejecting letters, '*',
  /// '#', ',', ';', URIs and extensions.
  ///
  /// Mirrors ContactInputBoundary.sanitizeContactInput (Kotlin); both are
  /// pinned to test/core/services/contact_number_input_vectors.txt.
  static String sanitizeContactInput(String raw) {
    final sanitized = StringBuffer();
    for (final rune in raw.runes) {
      if (_isInvisibleFormatting(rune)) continue;
      // Fullwidth ASCII only -- deliberately not a general NFKC, which would
      // let a superscript footnote digit join the number.
      final folded = rune >= 0xFF01 && rune <= 0xFF5E ? rune - 0xFEE0 : rune;
      sanitized.writeCharCode(_isSeparatorSpace(folded) ? 0x20 : folded);
    }
    return sanitized.toString();
  }

  /// The pick and manual-entry boundary: [sanitizeContactInput], then the
  /// unchanged dispatch rule. What it returns is what gets stored and dialed.
  static String? normalizedContactInputOrNull(String raw) {
    return normalizedCallableOrNull(sanitizeContactInput(raw));
  }

  /// Soft hyphen, Arabic letter mark, Mongolian vowel separator, zero-width
  /// characters, LRM/RLM, bidi embeddings/overrides/isolates, word joiner,
  /// invisible operators, deprecated format characters and the BOM.
  static bool _isInvisibleFormatting(int rune) =>
      rune == 0x00AD ||
      rune == 0x061C ||
      rune == 0x180E ||
      (rune >= 0x200B && rune <= 0x200F) ||
      (rune >= 0x202A && rune <= 0x202E) ||
      (rune >= 0x2060 && rune <= 0x2064) ||
      (rune >= 0x2066 && rune <= 0x206F) ||
      rune == 0xFEFF;

  /// Tab, '/' and every Unicode space separator (general category Zs).
  static bool _isSeparatorSpace(int rune) =>
      rune == 0x09 ||
      rune == 0x2F ||
      rune == 0x00A0 ||
      rune == 0x1680 ||
      (rune >= 0x2000 && rune <= 0x200A) ||
      rune == 0x202F ||
      rune == 0x205F ||
      rune == 0x3000;

  static Future<bool> openDialer(String number) async {
    final normalized = normalizedCallableOrNull(number);
    if (normalized == null) return false;

    if (Platform.isAndroid) {
      try {
        final opened = await _channel.invokeMethod<bool>('openDialer', {
          'number': normalized,
        });
        if (opened == true) {
          return true;
        }
      } on PlatformException {
        // Fallback handled below.
      }
    }

    final uri = Uri(scheme: 'tel', path: normalized);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Opens the dialer with the public emergency number typed in. The user
  /// presses call; nothing is dialled by itself. Kept apart from
  /// [openDialer] on purpose: that path validates a personal contact number
  /// (7-15 digits) and must keep rejecting short codes, and no automatic
  /// emergency flow may ever target this number (SPEC 0, K1/K2).
  static Future<bool> openEmergencyServicesDialer() async {
    try {
      return await launchUrl(
        Uri(scheme: 'tel', path: AppConstants.emergencyServicesNumber),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }

  /// Opens the system dialer with no number, so the user can type any number
  /// themselves. Used only where no stored number can be read.
  static Future<bool> openEmptyDialer() async {
    try {
      return await launchUrl(
        Uri(scheme: 'tel', path: ''),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
