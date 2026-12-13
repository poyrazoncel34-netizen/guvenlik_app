import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:guvenlik_app/constants/legal_texts.dart';
import 'package:guvenlik_app/core/constants/feature_access_matrix.dart';

void main() {
  group('release readiness policy files', () {
    test('Gradle release builds require production env and secrets', () {
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      final workflow = File('.github/workflows/release.yml').readAsStringSync();
      final buildScript = File(
        'scripts/build_production.sh',
      ).readAsStringSync();
      expect(gradle, contains('dartDefineValue("ENV")'));
      expect(gradle, contains('ENV=production'));
      expect(gradle, contains('REVENUECAT_ANDROID_API_KEY'));
      expect(gradle, contains('lower.startsWith("goog_")'));
      expect(gradle, contains('test_, sk_, and placeholder values'));
      expect(workflow, contains(r'[[ "$RC_KEY_LOWER" != goog_* ]]'));
      expect(workflow, contains('test_, sk_, and placeholder/smoke values'));
      expect(buildScript, contains(r'[[ "$RC_KEY_LOWER" != goog_* ]]'));
      expect(buildScript, contains('test_/sk_/placeholder reddedilir'));
      // ENCRYPTION_KEY söküldü (ölü EncryptionService, 2026-07-06);
      // geri sızmasını engelle.
      expect(gradle, isNot(contains('ENCRYPTION_KEY')));
    });

    test('CI smoke artifact cannot impersonate the Play application', () {
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      final ci = File('.github/workflows/ci.yml').readAsStringSync();
      final verifier = File('scripts/verify_release.sh').readAsStringSync();

      expect(gradle, contains('create("smoke")'));
      expect(gradle, contains('applicationIdSuffix = ".smoke"'));
      expect(gradle, contains('ENV=ci_smoke'));
      expect(gradle, contains('NON_RELEASE_SMOKE_REVENUECAT_KEY'));
      expect(ci, contains('--flavor smoke'));
      expect(ci, contains('--target-platform android-arm64,android-x64'));
      expect(ci, contains('--dart-define=ENV=ci_smoke'));
      expect(ci, isNot(contains('--flavor play')));
      expect(verifier, contains(r'FLAVOR="${FLAVOR:-smoke}"'));
      expect(verifier, contains(r'if [ "$FLAVOR" != "smoke" ]'));
      expect(verifier, contains(r'app:lint${CAP_FLAVOR}Release'));
      expect(verifier, contains('app:testPlayDebugUnitTest'));
      expect(verifier, contains('app:assemblePlayDebugAndroidTest'));
      expect(verifier, isNot(contains(r'app:test${CAP_FLAVOR}DebugUnitTest')));
      expect(
        verifier,
        isNot(contains(r'app:assemble${CAP_FLAVOR}DebugAndroidTest')),
      );
    });

    test('Play release is arm64-only while debug/smoke keep emulator x64', () {
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();

      expect(
        RegExp(
          r'abiFilters \+= listOf\("arm64-v8a"\)',
        ).allMatches(gradle).length,
        1,
      );
      expect(
        RegExp(
          r'abiFilters \+= listOf\("arm64-v8a", "x86_64"\)',
        ).allMatches(gradle).length,
        greaterThanOrEqualTo(2),
      );
      expect(gradle, isNot(contains('armeabi-v7a')));
    });

    test(
      'release pipeline pins upload identity and hard-fails artifact gates',
      () {
        final workflow = File(
          '.github/workflows/release.yml',
        ).readAsStringSync();
        final buildScript = File(
          'scripts/build_production.sh',
        ).readAsStringSync();
        final androidSurfaceAudit = File(
          'scripts/audit_android_release_surface.py',
        ).readAsStringSync();

        expect(workflow, contains('EXPECTED_UPLOAD_CERT_SHA256'));
        expect(workflow, contains('Verify upload certificate identity'));
        expect(workflow, contains('verify_16kb_alignment.sh'));
        expect(workflow, contains('jarsigner -verify'));
        expect(workflow, contains('SHA256SUMS'));
        expect(workflow, contains('app:lintPlayRelease'));
        expect(workflow, contains('Unexpected ABI'));
        expect(workflow, contains('arm64-v8a only'));
        expect(workflow, contains('audit_android_release_surface.py'));
        expect(workflow, contains('android-release-surface.json'));
        expect(buildScript, contains('audit_android_release_surface.py'));
        expect(androidSurfaceAudit, contains('ProxyAmazonBillingActivity'));
        expect(androidSurfaceAudit, contains('permission allowlist mismatch'));
        expect(androidSurfaceAudit, contains('unexpected exported component'));
        expect(workflow, contains('--target-platform android-arm64'));
        expect(
          workflow,
          isNot(contains('--target-platform android-arm64,android-x64')),
        );
        expect(buildScript, contains('jarsigner -verify'));
        expect(buildScript, contains('verify_16kb_alignment.sh'));
        expect(buildScript, isNot(contains('alignment kontrolü uyarı verdi')));
        expect(buildScript, isNot(contains('failed to strip debug symbols')));
      },
    );

    test(
      'CI and tagged releases audit Pub and Maven dependencies with OSV',
      () {
        final ci = File('.github/workflows/ci.yml').readAsStringSync();
        final release = File(
          '.github/workflows/release.yml',
        ).readAsStringSync();
        final scanner = File(
          'scripts/audit_dependencies_osv.sh',
        ).readAsStringSync();
        final evidenceGenerator = File(
          'scripts/generate_osv_evidence.py',
        ).readAsStringSync();

        expect(ci, contains('./scripts/audit_dependencies_osv.sh'));
        expect(release, contains('./scripts/audit_dependencies_osv.sh'));
        expect(scanner, contains('ecosystem: "Pub"'));
        expect(scanner, contains('ecosystem: "Maven"'));
        expect(scanner, contains('https://api.osv.dev/v1/querybatch'));
        expect(scanner, contains('--fail'));
        expect(evidenceGenerator, contains('OSV response count mismatch'));
        expect(evidenceGenerator, contains('sourceStatusSha256'));
        expect(evidenceGenerator, contains('pubspecLockSha256'));
        expect(evidenceGenerator, contains('gradleLockSha256'));
        expect(scanner, isNot(contains('--insecure')));
      },
    );

    test('Google Play build excludes optional Amazon billing adapter', () {
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();

      expect(gradle, contains('module = "purchases-store-amazon"'));
      expect(gradle, contains('module = "amazon-appstore-sdk"'));
      expect(
        gradle,
        contains('KoruBeni is distributed only through Google Play'),
      );
      expect(manifest, contains('ProxyAmazonBillingActivity'));
      expect(manifest, contains('tools:node="remove"'));
      expect(manifest, contains('tools:ignore="MissingClass"'));
      expect(manifest, isNot(contains('com.amazon.device.iap')));
    });

    test('Play declaration and data safety docs exist', () {
      expect(File('docs/play_console_declarations.md').existsSync(), isTrue);
      expect(
        File('docs/google_play_data_safety_notes.md').existsSync(),
        isTrue,
      );
      expect(File('docs/feature_matrix_verification.md').existsSync(), isTrue);
    });

    test(
      'privacy policy discloses RevenueCat and avoids stale profile photo claim',
      () {
        final privacy = File('store/privacy_policy.html').readAsStringSync();
        final disclosure = File(
          'store/aydinlatma_metni.html',
        ).readAsStringSync().toLowerCase();
        final publishedDisclosure = File(
          '.gh-pages-publish/aydinlatma.html',
        ).readAsStringSync().toLowerCase();
        final playForms = [
          File('store/DATA_SAFETY_FORM.md'),
          File('store/PLAY_CONSOLE_COPY_PASTE_PACK.md'),
          File('docs/play_console_declarations.md'),
        ].map((file) => file.readAsStringSync().toLowerCase()).join('\n');
        final englishPrivacy = File(
          'store/privacy_policy_en.html',
        ).readAsStringSync().toLowerCase();
        final legalTexts = File(
          'lib/constants/legal_texts.dart',
        ).readAsStringSync().toLowerCase();

        expect(privacy, contains('RevenueCat'));
        expect(privacy.toLowerCase(), isNot(contains('profil fotografi')));
        expect(disclosure, isNot(contains('profil fotoğrafı')));
        expect(publishedDisclosure, isNot(contains('profil fotoğrafı')));
        expect(publishedDisclosure, contains('sahte çağrı avatarı'));
        expect(publishedDisclosure, contains('ağ isteği'));
        expect(playForms, isNot(contains('profile/fake-call avatar')));
        expect(playForms, contains('fake-call avatar'));
        expect(englishPrivacy, isNot(contains('profile photo')));
        expect(englishPrivacy, contains('optional fake call avatar'));
        expect(legalTexts, isNot(contains('profil fotoğrafı')));
        expect(legalTexts, contains('sahte çağrı avatarı'));
      },
    );

    test(
      'map cache retention is disclosed and published mirrors do not drift',
      () {
        final legal = File('lib/constants/legal_texts.dart').readAsStringSync();
        final privacy = File('store/privacy_policy.html').readAsStringSync();
        final privacyEn = File(
          'store/privacy_policy_en.html',
        ).readAsStringSync();
        final disclosure = File(
          'store/aydinlatma_metni.html',
        ).readAsStringSync();

        expect(legal, contains('Harita karoları'));
        expect(legal, contains('Map tiles'));
        expect(privacy, contains("Harita karo cache'i"));
        expect(privacy, contains('128 MiB'));
        expect(privacyEn, contains('Map tile cache'));
        expect(privacyEn, contains('128 MiB'));
        expect(disclosure, contains('Harita karoları ve cache metası'));
        expect(disclosure, contains('yedi gün'));
        expect(
          File('.gh-pages-publish/privacy_policy.html').readAsStringSync(),
          privacy,
        );
        expect(
          File('.gh-pages-publish/index.html').readAsStringSync(),
          privacy,
        );
        expect(
          File('.gh-pages-publish/privacy_policy_en.html').readAsStringSync(),
          privacyEn,
        );
        expect(
          File('.gh-pages-publish/aydinlatma.html').readAsStringSync(),
          disclosure,
        );
      },
    );

    test(
      'every published legal mirror matches its store source byte-for-byte',
      () {
        // The GitHub Pages routes users and Play reviewers open are served from
        // `.gh-pages-publish/`. If a `store/` legal file is updated (e.g. via
        // scripts/bump_legal.sh) but its published mirror is not re-synced, the
        // deployed site silently drifts -- the exact failure that left a stale
        // KVKK privacy policy live. The `map cache` test above guards four of
        // these mirrors; `kullanim_sartlari.html` and `data_deletion.html` were
        // unguarded. This is the single authoritative parity guard for the full
        // set, so no published mirror can drift from its source undetected.
        const mirrors = <String, String>{
          '.gh-pages-publish/privacy_policy.html': 'store/privacy_policy.html',
          // index.html is the site root and must serve the privacy policy.
          '.gh-pages-publish/index.html': 'store/privacy_policy.html',
          '.gh-pages-publish/privacy_policy_en.html':
              'store/privacy_policy_en.html',
          '.gh-pages-publish/aydinlatma.html': 'store/aydinlatma_metni.html',
          '.gh-pages-publish/kullanim_sartlari.html':
              'store/kullanim_sartlari.html',
          '.gh-pages-publish/data_deletion.html': 'store/data_deletion.html',
        };

        final drift = <String>[];
        for (final entry in mirrors.entries) {
          final published = File(entry.key);
          final source = File(entry.value);
          expect(
            published.existsSync(),
            isTrue,
            reason: 'Published mirror ${entry.key} is missing.',
          );
          expect(
            source.existsSync(),
            isTrue,
            reason: 'Store source ${entry.value} is missing.',
          );
          if (published.readAsBytesSync().toString() !=
              source.readAsBytesSync().toString()) {
            drift.add('${entry.key} != ${entry.value}');
          }
        }

        expect(
          drift,
          isEmpty,
          reason:
              'Re-sync the published mirror from its store source before '
              'release. Run scripts/sync_privacy_policy.sh; never hand-edit one '
              'side. A deployed legal page that lags the in-app text is a '
              'compliance drift, not a formatting nit.',
        );
      },
    );

    test('store listing says panic SOS is free and names what Pro adds', () {
      final listing = File('store/play_store_listing_tr.md').readAsStringSync();
      expect(listing, contains('Panik/SOS'));
      expect(listing, contains('KoruBeni Pro'));
      expect(
        listing,
        isNot(contains('panik akışı KoruBeni Pro ile açılır')),
        reason: 'panic is free; the listing must not sell it as Pro',
      );
    });

    test('in-app copy never sells the panic flow as Pro', () {
      for (final path in [
        'assets/translations/tr-TR.json',
        'assets/translations/en-US.json',
      ]) {
        final text = File(path).readAsStringSync().toLowerCase();
        expect(
          text,
          isNot(contains('panik akışı korubeni pro ile açılır')),
          reason: '$path: panic is free; onboarding must not call it Pro',
        );
        expect(
          text,
          isNot(contains('panic flow is unlocked with korubeni pro')),
          reason: '$path: panic is free; onboarding must not call it Pro',
        );
      }
    });

    test('store screenshot README flags the Pro-era panic capture', () {
      final readme = File('store/screenshots/README.md').readAsStringSync();
      final shot = File(
        'store/screenshots/android/final/01_home_locked_panic.png',
      );
      if (shot.existsSync()) {
        expect(
          readme,
          contains('Reshoot required before the next upload'),
          reason:
              'The first upload screenshot still shows the Pro-locked SOS '
              'button; keep the reshoot warning until it is replaced.',
        );
      }
    });

    test('FeatureAccessMatrix keeps panic, contacts and siren free', () {
      expect(FeatureAccessMatrix.entries[PremiumFeature.panic]!.isFree, isTrue);
      expect(
        FeatureAccessMatrix.entries[PremiumFeature.contacts]!.isFree,
        isTrue,
      );
      expect(FeatureAccessMatrix.entries[PremiumFeature.siren]!.isFree, isTrue);
    });

    test('public copy does not claim contacts or siren are Pro-only', () {
      final files = [
        File('store/google_play_listing.md'),
        File('store/play_store_listing_tr.md'),
        File('store/play_store_listing_en.md'),
        File('store/STORE_LISTING_COPY_PASTE.md'),
        File('store/kullanim_sartlari.html'),
        File('.gh-pages-publish/kullanim_sartlari.html'),
        File('docs/play_console_declarations.md'),
      ].where((file) => file.existsSync());

      final violations = <String>[];
      final patterns = [
        RegExp(
          r'(contacts?|kişiler|acil kişi|rehber)[^\n.]{0,80}\bpro\b',
          caseSensitive: false,
        ),
        RegExp(
          r'\bpro\b[^\n.]{0,80}(contacts?|kişiler|acil kişi|rehber)',
          caseSensitive: false,
        ),
        RegExp(r'siren[^\n.]{0,80}\bpro\b', caseSensitive: false),
        RegExp(r'\bpro\b[^\n.]{0,80}siren', caseSensitive: false),
      ];

      for (final file in files) {
        final content = file.readAsStringSync();
        final contentForProOnlyScan = content
            .split('\n')
            .where(
              (line) =>
                  !line.toLowerCase().contains('siren ücretsiz') &&
                  !line.toLowerCase().contains('siren are free'),
            )
            .join('\n');
        for (final pattern in patterns) {
          if (pattern.hasMatch(contentForProOnlyScan)) {
            violations.add('${file.path}:${pattern.pattern}');
          }
        }
      }
      expect(violations, isEmpty);
    });

    test('full-screen intent is absent and docs prohibit declaring it', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(
        manifest,
        isNot(contains('android.permission.USE_FULL_SCREEN_INTENT')),
      );

      final declarations = File(
        'docs/play_console_declarations.md',
      ).readAsStringSync();
      expect(declarations, contains('USE_FULL_SCREEN_INTENT` — NOT DECLARED'));

      final notes = File(
        'store/permissions_declaration_notes.md',
      ).readAsStringSync();
      expect(notes, contains('USE_FULL_SCREEN_INTENT` | Not requested'));
    });

    test(
      'audio recording and microphone collection are disabled in docs/code',
      () {
        final manifest = File(
          'android/app/src/main/AndroidManifest.xml',
        ).readAsStringSync();
        expect(manifest, isNot(contains('android.permission.RECORD_AUDIO')));
        expect(
          manifest,
          isNot(contains('android.permission.FOREGROUND_SERVICE_MICROPHONE')),
        );

        final inventory = File(
          'docs/kvkk_veri_isleme_envanteri.md',
        ).readAsStringSync().toLowerCase();
        expect(inventory, contains('mikrofon/ses kaydı: devre dış'));
        expect(inventory, contains('record_audio'));
        expect(inventory, isNot(contains('consent_audio')));
        expect(inventory, isNot(contains('delil niteliğinde kayıt')));
      },
    );

    test('KVKK inventory avoids stale crash biometric and transfer claims', () {
      final inventory = File(
        'docs/kvkk_veri_isleme_envanteri.md',
      ).readAsStringSync().toLowerCase();
      final verbis = File(
        'docs/verbis_muafiyet_notu.md',
      ).readAsStringSync().toLowerCase();
      final combined = '$inventory\n$verbis';

      expect(combined, isNot(contains('sentry')));
      expect(combined, isNot(contains('dsn')));
      expect(combined, contains('biyometrik kilit devre dış'));
      expect(combined, contains('google play billing'));
      expect(combined, contains('revenuecat'));
      expect(combined, contains('openstreetmap'));
      expect(
        combined,
        isNot(contains('hiçbir üçüncü tarafa veri aktarımı yapılmaz')),
      );
      expect(combined, isNot(contains('sıfır veri aktarımı')));
    });

    test('privacy docs disclose provider network behavior conservatively', () {
      final disclosure = File(
        'store/aydinlatma_metni.html',
      ).readAsStringSync().toLowerCase();
      final appStoreReference = File(
        'store/app_store_privacy_labels.md',
      ).readAsStringSync().toLowerCase();

      expect(disclosure, contains('openstreetmap'));
      expect(disclosure, contains('ağ isteği'));
      expect(disclosure, isNot(contains('kişisel veri aktarımı gerçekleşmez')));
      expect(appStoreReference, contains('eski planlama referansıdır'));
      expect(appStoreReference, contains('not_applicable / future_scope'));
      expect(appStoreReference, contains('google play billing / revenuecat'));
      expect(appStoreReference, contains('openstreetmap'));
      expect(
        appStoreReference,
        isNot(contains('üçüncü taraflarla paylaşılmaz')),
      );
    });

    test('production-facing legal URLs do not use placeholders', () {
      final constants = File(
        'lib/core/constants/app_constants.dart',
      ).readAsStringSync();
      final dataDeletion = File('store/data_deletion.html').readAsStringSync();

      expect(
        constants,
        contains('https://poyrazoncel34-netizen.github.io/guvenlik_app'),
      );
      expect(constants, isNot(contains('TODO_PUBLIC_ACCOUNT_DELETION_URL')));
      expect(dataDeletion, isNot(contains('TODO_PUBLIC_ACCOUNT_DELETION_URL')));
    });

    test(
      'legal copy does not claim guardian consent or in-app age verification',
      () {
        final privacy = File('store/privacy_policy.html').readAsStringSync();
        final disclosure = File(
          'store/aydinlatma_metni.html',
        ).readAsStringSync();

        expect(privacy, isNot(contains('vasi onay')));
        expect(privacy, isNot(contains('yas dogrulamasi yapilir')));
        expect(disclosure, isNot(contains('veli veya vasi')));
        expect(disclosure, isNot(contains('yaş doğrulaması yapılmaktadır')));
      },
    );

    test('canonical legal text versions stay pinned', () {
      expect(LegalTexts.termsVersion, '4.2.0');
      expect(LegalTexts.kvkkVersion, '3.6.0');
      // Terms date is unchanged (content unchanged); KVKK/privacy carry their
      // own revision date after the first-responder claim removal.
      expect(LegalTexts.lastUpdated, '13 Aralık 2026');
      expect(LegalTexts.lastUpdatedKvkk, '13 Aralık 2026');

      final disclosure = File('store/aydinlatma_metni.html').readAsStringSync();
      final publishedDisclosure = File(
        '.gh-pages-publish/aydinlatma.html',
      ).readAsStringSync();
      final disclosureScreen = File(
        'lib/screens/legal/kvkk_disclosure_screen.dart',
      ).readAsStringSync();
      final consentScreen = File(
        'lib/screens/legal/unified_consent_screen.dart',
      ).readAsStringSync();
      expect(disclosure, contains('Sürüm 3.6.0'));
      expect(disclosure, contains('13 Aralık 2026'));
      expect(publishedDisclosure, contains('Sürüm 3.6.0'));
      expect(disclosureScreen, contains('LegalTexts.lastUpdatedKvkk'));
      expect(consentScreen, contains('LegalTexts.lastUpdatedKvkk'));
      expect(publishedDisclosure, contains('13 Aralık 2026'));
    });
  });
}
