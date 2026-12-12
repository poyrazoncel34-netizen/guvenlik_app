import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'emergency_platform_service.dart';
import 'emergency_session_contract.dart';

/// Reads the native PANIC session without holding a token.
typedef PanicSessionDiscovery = Future<SessionSnapshot> Function();

/// Reads the native session of one kind without holding a token.
typedef NativeSessionDiscovery =
    Future<SessionSnapshot> Function(EmergencySessionKind kind);

/// Reports whether a safety session — Check-In, Safe Walk, or a running PANIC
/// countdown — is still live, without requiring the caller to hold a
/// [SessionToken].
///
/// This exists for ONE caller: the pre-authentication lock screen. A local
/// data reset performed before the PIN is entered cancels every `PREPARING`
/// and `ARMED` native session and deletes the emergency contacts. Under the
/// duress model an attacker holding the device must not be able to do that,
/// so the reset is refused while a session projection exists.
///
/// The Check-In / Safe Walk projection is deliberately the same
/// SharedPreferences blob `CheckInService` writes, so the probe cannot
/// disagree with the running session for a reason the user could not observe.
///
/// PANIC has NO such Dart projection: it is armed straight into the native
/// coordinator's durable store. Reading only the SharedPreferences keys
/// therefore answered "no session" while a countdown was `ARMED`, and
/// `EmergencySessionCoordinator.wipe()` refuses only `CLAIMED` — it CANCELS
/// `PREPARING`/`ARMED`. An attacker holding the device could silence a live
/// SOS through the forgot-PIN or bootstrap-recovery reset without ever
/// knowing the PIN. The native slot is consulted here for that reason.
///
/// Check-In and Safe Walk are armed into the same native store, and the
/// SharedPreferences projection can be missing while the native slot is still
/// `ARMED` (cleared app data, a rejected revision, a crash between the native
/// arm and the projection write). Reading only the projection let the
/// forgot-PIN reset cancel a live Check-In without the PIN (2026-12-12), so
/// the native slots of those kinds are consulted too.
///
/// A read failure is treated as "a session may be active" (fail-closed):
/// refusing a destructive reset is recoverable (unlock, or reinstall), a
/// wrongly cancelled safety session is not.
class SafetySessionActivityProbe {
  const SafetySessionActivityProbe({
    Future<SharedPreferences> Function()? preferencesLoader,
    PanicSessionDiscovery? panicDiscovery,
    NativeSessionDiscovery? sessionDiscovery,
  }) : _preferencesLoader = preferencesLoader ?? SharedPreferences.getInstance,
       _panicDiscovery = panicDiscovery,
       _sessionDiscovery = sessionDiscovery;

  final Future<SharedPreferences> Function() _preferencesLoader;
  final PanicSessionDiscovery? _panicDiscovery;
  final NativeSessionDiscovery? _sessionDiscovery;

  /// Native kinds besides PANIC whose live sessions a reset would cancel.
  static const List<EmergencySessionKind> projectedNativeKinds =
      <EmergencySessionKind>[
        EmergencySessionKind.checkIn,
        EmergencySessionKind.safeWalk,
      ];

  static const SafetySessionActivityProbe instance =
      SafetySessionActivityProbe();

  /// Persistence keys owned by `CheckInService._stateKey`. Keep in sync: a
  /// renamed key must be added here, otherwise the guard silently stops
  /// protecting that session kind.
  static const List<String> sessionStateKeys = <String>[
    'check_in_state_v2',
    'safe_walk_state_v2',
  ];

  Future<bool> hasActiveSession() async {
    if (await hasActivePanicSession()) return true;
    for (final kind in projectedNativeKinds) {
      if (await hasActiveNativeSession(kind)) return true;
    }
    try {
      final preferences = await _preferencesLoader();
      for (final key in sessionStateKeys) {
        if (_isActiveState(preferences.getString(key))) return true;
      }
      return false;
    } on Exception {
      return true;
    }
  }

  /// Whether the native PANIC slot holds a session that is not finished.
  ///
  /// Visible for tests; [hasActiveSession] already includes it.
  Future<bool> hasActivePanicSession() =>
      _isLive(_panicDiscovery ?? () => _discover(EmergencySessionKind.panic));

  /// Whether the native slot of [kind] holds a session that is not finished.
  ///
  /// Visible for tests; [hasActiveSession] already includes it.
  Future<bool> hasActiveNativeSession(EmergencySessionKind kind) {
    if (kind == EmergencySessionKind.panic) return hasActivePanicSession();
    final discover = _sessionDiscovery ?? _discover;
    return _isLive(() => discover(kind));
  }

  static Future<bool> _isLive(Future<SessionSnapshot> Function() read) async {
    try {
      final snapshot = await read();
      return switch (snapshot.status) {
        SessionReadStatus.present =>
          snapshot.lifecycleState != EmergencySessionLifecycle.absent &&
              !snapshot.lifecycleState.isTerminal,
        SessionReadStatus.absent => false,
        // Not proof that nothing is armed.
        SessionReadStatus.corrupted || SessionReadStatus.unknown => true,
      };
    } on Exception {
      return true;
    }
  }

  static Future<SessionSnapshot> _discover(EmergencySessionKind kind) {
    // No native coordinator means no native session to protect, so this is
    // not a bypass: sessions are only ever armed through the Android runtime.
    if (!EmergencyPlatformService.instance.isSupported) {
      return Future<SessionSnapshot>.value(
        const SessionSnapshot(status: SessionReadStatus.absent),
      );
    }
    return EmergencyPlatformService.instance.discoverEmergencySession(kind);
  }

  bool _isActiveState(String? raw) {
    if (raw == null || raw.isEmpty) return false;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return true;
      return decoded['active'] == true;
    } on FormatException {
      // An unparsable blob is not proof that nothing is armed.
      return true;
    }
  }
}
