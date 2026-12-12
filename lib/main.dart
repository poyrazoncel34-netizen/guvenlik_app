// ============================================================================
// KORUBENI - GUVENLIK UYGULAMASI
// ============================================================================

import 'dart:async';

import 'dart:ui';
import 'package:flutter/foundation.dart'
    show FlutterExceptionHandler, kIsWeb, kReleaseMode, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'core/navigation/app_navigator.dart';
import 'presentation/providers/providers.dart';
import 'screens/app_root.dart';
import 'screens/bootstrap_recovery_screen.dart';
import 'core/services/crash_log_service.dart';
import 'core/widgets/emergency_trigger_host.dart';
import 'core/design_tokens.dart';
import 'core/widgets/app_privacy_shield.dart';
import 'core/services/local_logger_service.dart';
import 'core/services/app_bootstrap_service.dart';
import 'core/services/app_reset_service.dart';
import 'core/services/android_intent_service.dart';
import 'core/services/contact_service.dart';
import 'core/services/funnel_metrics_service.dart';
import 'core/services/safety_session_activity_probe.dart';
import 'core/services/best_effort_startup.dart';
import 'core/services/startup_best_effort_services.dart';
import 'core/services/notification_service.dart';
import 'core/constants/feature_access_matrix.dart';
import 'core/config/app_environment.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Release log hygiene: silence app-level debugPrint so logs never reach
  // logcat. Local diagnostics below persist allowlisted event codes only.
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  AppEnvironment.validateReleaseConfiguration(isReleaseMode: kReleaseMode);
  // 0) ErrorWidget.builder MUST be set BEFORE runApp so ANY error is caught
  ErrorWidget.builder = (FlutterErrorDetails details) {
    assert(() {
      debugPrint('ErrorWidget caught: ${details.exception}');
      return true;
    }());
    final translatedTitle = 'error_title'.tr();
    final errorTitle = translatedTitle == 'error_title'
        ? 'Uygulama başlatılamadı'
        : translatedTitle;
    final translatedRestart = 'error_restart'.tr();
    final errorRestart = translatedRestart == 'error_restart'
        ? 'Lütfen uygulamayı kapatıp yeniden açın.'
        : translatedRestart;
    return MaterialApp(
      home: Scaffold(
        backgroundColor: const Color(0xFF0A1B2A),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: IconSizes.hero,
                  color: Colors.amber,
                ),
                const SizedBox(height: 16),
                Text(
                  errorTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  kReleaseMode
                      ? 'app_error_fallback_body'.tr()
                      : (details.exception.toString().length > 200
                            ? details.exception.toString().substring(0, 200)
                            : details.exception.toString()),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 16),
                Text(
                  errorRestart,
                  style: const TextStyle(color: Colors.white60),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  };

  final criticalBootstrap = await _runCriticalBootstrap();
  if (!criticalBootstrap.isReady) {
    final reasonCode = criticalBootstrap.reasonCode ?? 'unknown';
    if (AppBootstrapService.offersLocalRecovery(reasonCode)) {
      runApp(
        // The recovery copy is translated; without this wrapper `.tr()` has no
        // loaded catalogue and renders raw keys. Same locale setup as the app.
        EasyLocalization(
          supportedLocales: const [Locale('tr', 'TR')],
          path: 'assets/translations',
          startLocale: const Locale('tr', 'TR'),
          fallbackLocale: const Locale('tr', 'TR'),
          child: Builder(
            builder: (context) => MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.darkTheme,
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              home: BootstrapRecoveryScreen(
                reasonCode: reasonCode,
                retryBootstrap: () async =>
                    (await _runCriticalBootstrap()).isReady,
                hasActiveSafetySession:
                    SafetySessionActivityProbe.instance.hasActiveSession,
                resetLocalData: AppResetService.clearLocalData,
                // Re-enter the normal bootstrap from the process root. No
                // recovery callback can construct KoruBeniApp directly and
                // bypass a critical check that may have changed since the last
                // attempt.
                onRecovered: main,
                openEmergencyDialer: _openRecoveryDialer,
              ),
            ),
          ),
        ),
      );
      return;
    }
    runApp(
      ErrorWidget.builder(
        FlutterErrorDetails(
          exception: StateError(
            'CRITICAL_BOOTSTRAP_${criticalBootstrap.reasonCode}',
          ),
        ),
      ),
    );
    return;
  }

  // Best-effort services cannot change the critical bootstrap decision.
  try {
    FeatureAccessMatrix.debugPrintMatrix();

    final services = buildStartupBestEffortServices(isWeb: kIsWeb);
    await initializeBestEffortServices(services);
  } catch (_) {
    // Non-critical initialization failures remain degraded local features.
  }

  installUnhandledErrorHandlers();
  // Device-local only; see FunnelMetricsService. Never awaited.
  unawaited(FunnelMetricsService.instance.recordOnce(FunnelStep.firstOpen));

  // Android 15 (API 35) enforces edge-to-edge for any app targeting SDK 35
  // or higher. Opt in explicitly so the engine never falls back to the
  // legacy inset behavior, and so transparent status/nav bars are applied
  // before the first frame paints. Per-Scaffold SafeArea remains required.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0A1B2A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    EasyLocalization(
      // First production market/runtime is intentionally Turkish-only. Keep
      // the English catalog as an internal parity reference until that runtime
      // path has its own device and Play evidence.
      supportedLocales: const [Locale('tr', 'TR')],
      path: 'assets/translations',
      startLocale: const Locale('tr', 'TR'),
      fallbackLocale: const Locale('tr', 'TR'),
      child: const KoruBeniApp(),
    ),
  );
}

/// Installs the process-wide local-only error boundary used by [main].
///
/// Optional callbacks expose only the two OS/plugin boundaries so widget tests
/// can invoke the actual installed handlers without opening a database.
@visibleForTesting
void installUnhandledErrorHandlers({
  void Function(LocalErrorCode code)? crashRecorder,
  void Function(LocalErrorCode code)? localLogger,
  FlutterExceptionHandler? debugPresenter,
  bool? releaseMode,
}) {
  final record = crashRecorder ?? CrashLogService.instance.record;
  final log = localLogger ?? LocalLoggerService.instance.errorCode;
  final present = debugPresenter ?? FlutterError.presentError;
  final isRelease = releaseMode ?? kReleaseMode;

  FlutterError.onError = (details) {
    record(LocalErrorCode.flutterFrameworkUnhandled);
    log(LocalErrorCode.flutterFrameworkUnhandled);
    assert(() {
      debugPrint('FlutterError: ${details.exception}');
      return true;
    }());
    // Framework exception text/stacks can contain PII. Keep raw presentation
    // in debug builds only; release diagnostics use the structured code above.
    if (!isRelease) {
      present(details);
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    record(LocalErrorCode.platformDispatcherUnhandled);
    log(LocalErrorCode.platformDispatcherUnhandled);
    assert(() {
      debugPrint('PlatformDispatcher.onError: $error');
      return true;
    }());
    // Returning false causes the engine to print the raw exception/stack.
    // Release handles it locally to preserve logcat privacy; debug retains the
    // default crash visibility for developers.
    return isRelease;
  };
}

/// The critical preliminary steps, in the order `main` has always run them.
///
/// Kept as a top-level list so the bootstrap-recovery retry re-runs exactly
/// these steps rather than a second, drifting copy of them.
List<CriticalBootstrapStep> _criticalPreliminarySteps() => [
  CriticalBootstrapStep('localization', EasyLocalization.ensureInitialized),
  CriticalBootstrapStep('localePreferences', () async {
    final prefs = await SharedPreferences.getInstance();
    final storedLocale = prefs.getString('locale');
    if (storedLocale != null && storedLocale != 'tr_TR') {
      if (!await prefs.remove('locale')) {
        throw StateError('LOCALE_RESET_FAILED');
      }
    }
  }),
];

/// Recovery-screen exit to a human: the system dialer, prefilled with the
/// primary contact when that store can still be read within two seconds,
/// otherwise empty. The user presses call; nothing dials automatically.
Future<bool> _openRecoveryDialer() async {
  try {
    final contact = await ContactService.getEmergencyContact().timeout(
      const Duration(seconds: 2),
    );
    final phone = contact?.phone;
    if (phone != null && await AndroidIntentService.openDialer(phone)) {
      return true;
    }
  } catch (_) {
    // Unreadable or slow store: fall through to the empty dialer.
  }
  return AndroidIntentService.openEmptyDialer();
}

Future<CriticalBootstrapResult> _runCriticalBootstrap() =>
    AppBootstrapService.production(
      preliminarySteps: _criticalPreliminarySteps(),
    ).initializeCritical();

// ============================================================================
// ANA UYGULAMA
// ============================================================================

/// Preserves Android accessibility scaling through the release acceptance
/// boundary of 200%. Larger values are bounded until every screen has passed
/// the corresponding reflow matrix on physical devices.
TextScaler appTextScaler(TextScaler systemScaler) =>
    systemScaler.clamp(minScaleFactor: 1.0, maxScaleFactor: 2.0);

class KoruBeniApp extends StatefulWidget {
  const KoruBeniApp({super.key});

  @override
  State<KoruBeniApp> createState() => _KoruBeniAppState();
}

class _KoruBeniAppState extends State<KoruBeniApp> {
  @override
  void initState() {
    super.initState();
    NotificationService.instance.routePendingFakeCallLaunchWhenReady();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: AppProviders.providers,
      child: EmergencyTriggerHost(
        child: MaterialApp(
          navigatorKey: rootNavigatorKey,
          scaffoldMessengerKey: rootScaffoldMessengerKey,
          // Enables Android state restoration for the whole app: without a
          // root bucket every `RestorationMixin` below is inert,
          // `registerForRestoration` silently keeps its default value, and a
          // half-typed emergency contact is lost to any OS-initiated process
          // death. Measured on an API 36 emulator: before this line the drafts
          // were gone after `adb shell am kill`; after it they came back.
          //
          // THIS LINE HAS A PRECONDITION, and it is not obvious. `WidgetsApp`
          // gives its Navigator `restorationScopeId: 'nav'` unconditionally, so
          // turning restoration on ALSO turns on route-history restoration. If
          // the app destroys its initial route, the restored history comes back
          // empty and `assert(_history.isNotEmpty)` in navigator.dart bricks the
          // app on every resume. Startup used to do exactly that, four times
          // over, with `pushReplacement`/`pushAndRemoveUntil`; that is why
          // `home:` is now the [AppRoot] shell, which swaps destinations as
          // STATE and never touches the route stack. Do not reintroduce a
          // top-level route replacement without re-reading
          // lib/screens/app_root.dart and
          // test/screens/state_restoration_navigator_precondition_test.dart.
          restorationScopeId: 'korubeni',
          debugShowCheckedModeBanner: false,
          title: 'KoruBeni',
          theme: AppTheme.darkTheme,
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: appTextScaler(mediaQuery.textScaler),
              ),
              // ZLayer.shield: nothing may render above the privacy shield or
              // the PIN gate. The token named that invariant and had no
              // consumer, so nothing held it. This is the consumer.
              child: AppPrivacyShield(
                layer: ZLayer.shield,
                child: Semantics(
                  label: 'app_semantics_label'.tr(),
                  hint: 'app_semantics_hint'.tr(),
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            );
          },
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          home: const AppRoot(),
        ),
      ),
    );
  }
}
