import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'android_intent_service.dart';

/// Opens the phone's own messaging app with a ready-written text for one
/// emergency contact. The user presses Send there.
///
/// What this is NOT, on purpose:
///   * not an automatic sender. KoruBeni holds no SEND_SMS permission and no
///     native sender; nothing leaves the phone unless the user presses Send in
///     the messaging app. That keeps the Play SMS-permission policy out of the
///     build and keeps the emergency call path exactly as it was.
///   * not a clipboard writer. The text goes straight into the composer intent,
///     never through the system clipboard (see the emergencyMessage tripwire).
///   * not on the dispatch path. It is offered only after the call step, as a
///     follow-up the user chooses.
///
/// One recipient per message: several recipients turn a text into a group MMS
/// on many Android phones, and MMS needs mobile data. A plain one-to-one text
/// works on voice signal alone.
abstract final class ContactMessageService {
  /// Five decimals is about one metre, which is as precise as a phone fix gets.
  static const int coordinateDecimals = 5;

  /// A link every phone opens: Google Maps on Android, the browser elsewhere.
  /// Coordinates are written with a dot whatever the device locale, because a
  /// Turkish-locale comma would break the link.
  static String mapsLink(double latitude, double longitude) {
    if (!_isValidCoordinate(latitude, longitude)) {
      throw ArgumentError('Coordinates out of range: $latitude, $longitude');
    }
    final lat = latitude.toStringAsFixed(coordinateDecimals);
    final lng = longitude.toStringAsFixed(coordinateDecimals);
    return 'https://maps.google.com/?q=$lat,$lng';
  }

  static bool _isValidCoordinate(double latitude, double longitude) =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;

  /// The composer address for [rawNumber], or null when the number is not a
  /// single callable phone number. Uses the same validator as the dialer, so
  /// a stored value that could not be called cannot be messaged either.
  ///
  /// The body is percent-encoded by hand: `Uri(queryParameters: ...)` writes
  /// spaces as `+`, and several Android messaging apps show those literally.
  static Uri? composerUri(String rawNumber, String body) {
    final number = AndroidIntentService.normalizedCallableOrNull(rawNumber);
    if (number == null) return null;
    final encodedBody = Uri.encodeComponent(body);
    return Uri.parse('sms:$number?body=$encodedBody');
  }

  /// Joins the non-empty lines of a message in order.
  static String joinLines(Iterable<String?> lines) => lines
      .whereType<String>()
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .join('\n');

  /// Opens the messaging app. Returns false when the number is not callable
  /// or no app took the request; the caller then says so on screen.
  static Future<bool> openComposer(
    String rawNumber,
    String body, {
    @visibleForTesting Future<bool> Function(Uri uri)? launcher,
  }) async {
    final uri = composerUri(rawNumber, body);
    if (uri == null) return false;
    try {
      return await (launcher ?? _launchExternal)(uri);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _launchExternal(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);
}
