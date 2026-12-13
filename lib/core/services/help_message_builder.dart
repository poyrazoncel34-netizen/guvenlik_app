import 'package:battery_plus/battery_plus.dart';
import 'package:geolocator/geolocator.dart';

import 'contact_message_service.dart';
import 'consent_gate_service.dart';
import 'location_service.dart';

/// A position worth putting in a help message, with how old it is.
class HelpMessageLocation {
  final double latitude;
  final double longitude;
  final DateTime? measuredAt;

  /// False when the fix is the last known one rather than a fresh reading.
  final bool isCurrent;

  const HelpMessageLocation({
    required this.latitude,
    required this.longitude,
    this.measuredAt,
    this.isCurrent = true,
  });
}

typedef HelpMessageTranslate =
    String Function(String key, Map<String, String> namedArgs);

/// Builds the text the user sends to an emergency contact after the panic
/// call step. Pure: the caller passes the translation function, so the exact
/// wording is testable without a widget tree.
///
/// The message is short and first-person, because the user sends it from
/// their own number: the contact already knows who it is from.
abstract final class HelpMessageBuilder {
  /// A fix older than this is labelled "last known", whatever its source said.
  static const Duration staleAfter = Duration(minutes: 10);

  static String build({
    required HelpMessageTranslate tr,
    required DateTime now,
    HelpMessageLocation? location,
    int? batteryPercent,
  }) {
    return ContactMessageService.joinLines([
      tr('help_message_intro', const {}),
      _locationLine(tr, now, location),
      if (batteryPercent != null &&
          batteryPercent >= 0 &&
          batteryPercent <= 100)
        tr('help_message_battery', {'percent': '$batteryPercent'}),
      tr('help_message_footer', const {}),
    ]);
  }

  static String _locationLine(
    HelpMessageTranslate tr,
    DateTime now,
    HelpMessageLocation? location,
  ) {
    if (location == null) return tr('help_message_no_location', const {});
    final String link;
    try {
      link = ContactMessageService.mapsLink(
        location.latitude,
        location.longitude,
      );
    } on ArgumentError {
      return tr('help_message_no_location', const {});
    }
    final measuredAt = location.measuredAt;
    final isOld =
        !location.isCurrent ||
        (measuredAt != null && now.difference(measuredAt) > staleAfter);
    final time = measuredAt == null ? null : formatTime(now, measuredAt);
    if (isOld) {
      return time == null
          ? tr('help_message_location_old_untimed', {'link': link})
          : tr('help_message_location_old', {'time': time, 'link': link});
    }
    return time == null
        ? tr('help_message_location_untimed', {'link': link})
        : tr('help_message_location', {'time': time, 'link': link});
  }

  /// "14:05" for today, "12.12 14:05" for another day. Local time, 24-hour,
  /// as Turkish phones show it.
  static String formatTime(DateTime now, DateTime at) {
    final local = at.toLocal();
    final today = now.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    final clock = '${two(local.hour)}:${two(local.minute)}';
    final sameDay =
        local.year == today.year &&
        local.month == today.month &&
        local.day == today.day;
    return sameDay ? clock : '${two(local.day)}.${two(local.month)} $clock';
  }
}

/// Gathers what the help message needs. Never on the dispatch path: it runs
/// after the call step, from a button or from the result screen opening.
class HelpMessageInputs {
  HelpMessageInputs({
    LocationService? locationService,
    Battery? battery,
    bool Function()? locationConsent,
  }) : _locationService = locationService ?? LocationService(),
       _battery = battery ?? Battery(),
       _locationConsent =
           locationConsent ?? ConsentGateService.isLocationAllowed;

  final LocationService _locationService;
  final Battery _battery;

  /// The in-app KVKK location consent. Withdrawing it does not revoke the OS
  /// permission, so the OS permission alone is not enough: without this
  /// consent no position is read and the text goes without one.
  final bool Function() _locationConsent;

  /// The best position available. With [mayPrompt] false it never shows the
  /// permission dialog (used to fetch early, as soon as the result screen
  /// opens); with true the user has just pressed "send my location", so the
  /// system prompt is the expected next step.
  Future<HelpMessageLocation?> location({required bool mayPrompt}) async {
    try {
      if (!_locationConsent()) return null;
      if (!mayPrompt) {
        final permission = await _locationService.checkPermission();
        if (permission != LocationPermission.always &&
            permission != LocationPermission.whileInUse) {
          return null;
        }
      }
      final result = await _locationService.getCurrentLocation();
      final position = result.position;
      if (position == null) return null;
      return HelpMessageLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        measuredAt: result.measuredAt,
        isCurrent: result.isCurrent,
      );
    } catch (_) {
      return null;
    }
  }

  Future<int?> batteryPercent() async {
    try {
      final level = await _battery.batteryLevel.timeout(
        const Duration(seconds: 2),
      );
      return level >= 0 && level <= 100 ? level : null;
    } catch (_) {
      return null;
    }
  }
}
