# Play Console Data Safety Form Answers

Dashboard completion is PLAY_CONSOLE / NEEDS_OPERATOR_ACTION. This file prepares conservative copy and must be reconciled with the final Play Console form before submission.

Testing track nuance: Play Console internal testing may not require the Data Safety section before the first internal rollout, depending on the account/app state. Closed testing, open testing, and production submission require the Data Safety form where Play Console presents it. Legal/privacy docs must still match the shipped build before any internal test is shared.

## General Answer

**Does your app collect or share any of the required user data types?**  
Answer: Yes, because optional Pro subscription processing uses Google Play Billing / RevenueCat, and online map screens may contact the configured map tile provider.

Do not mark local-only data as developer-collected/shared merely because it is stored on the device.

## Data Types

| Data type | Play Console stance | Notes |
| --- | --- | --- |
| Location | Conservative disclosure needed for the Map screen | Location is read only while the user has the Map screen open, or on the screen after the emergency call when the user has given the in-app location consent; there it is put into a text that opens in the user's own messaging app and leaves the device only if the user presses Send (a user-initiated share, not collection by the developer). The panic dispatch, Check-In and Safe Walk do NOT use location by themselves (verified at runtime with the permission revoked). No developer backend receives it, and no raw coordinate is transmitted. Online map tile requests do send IP, User-Agent and tile z/x/y to the tile provider; at the zooms the app actually requests (15-16) one tile covers roughly 0.85-0.21 km² at 41°N, which is inside Google Play's PRECISE band (<3 km²), so the viewed area — and with it the user's approximate position while the map is centred on them — is derivable by the tile provider. |
| Contacts | Local-only unless the user invokes Android call/contact flows | The app does not read the full contacts list. It stores only emergency contacts selected or entered by the user, locally on the device. Do not claim developer collection/sharing if no off-device transfer is introduced. |
| Optional profile name | Local-only | Device-only personalization. |
| Optional photos/images | Local-only | User-selected fake-call avatar images stay on device; no cloud upload. |
| Phone number | Not collected by developer backend | Emergency contact numbers are stored locally. While a safety session is armed, a normalized target is kept in Android device-protected app storage for reboot/locked-boot recovery and may be passed to Android Telecom at expiry. A fallback target is retained app-private for at most 24 hours and removed on action/dismiss/TTL. |
| Purchase history / subscription status | Processed by Google Play Billing and RevenueCat | Required for optional KoruBeni Pro entitlement verification and restore. |
| Anonymous app/device/subscription identifiers and IP address (connection-level) | Processed by RevenueCat / Google Play Billing where applicable | RevenueCat is lazily configured only after current legal acceptance and a Pro/paywall/restore or prior-Pro-hint path. Used for purchase verification, entitlement status, fraud prevention, and restore. The prior-Pro hint is local and is not entitlement proof. |
| Payment card credentials | Not collected by developer | Handled by Google Play. |
| Crash logs / analytics / ads data | Not collected in this release based on repo verification | No Firebase Analytics, Crashlytics, Sentry, ads SDK, UGC, auth backend, or cloud database in current Play build. |
| Audio / microphone | Not collected | Android Play release does not request microphone permission or record audio. |

## Copy-Paste Summary

```text
KoruBeni does not operate a developer backend. Emergency contacts, profile data, PIN, fake-call settings, local activity history, and consent records are stored on device. The app does not read the full contacts list; it stores only emergency contacts selected or entered by the user. An armed safety session keeps only a minimal device-protected token/deadline/normalized-target envelope for reboot recovery; a fallback target is app-private for at most 24 hours and is removed on action, dismiss, or TTL. Optional Pro subscription processing is handled by Google Play Billing and RevenueCat, which is configured lazily after current legal acceptance. Online map screens may request map tiles from the configured map tile provider, currently OpenStreetMap tile infrastructure, only for the map viewport the user actively opens; this can expose IP, User-Agent, and requested tile coordinates. Default-provider tiles are kept in an app-private bounded cache according to HTTP cache directives, or for seven days when no usable directive is supplied, and are removed with app-data reset/uninstall. The app does not bulk download, scrape, pre-seed, create offline packs, or package OpenStreetMap public tiles. The app does not use ads, analytics, remote crash reporting SDKs, auth backend, cloud database, SMS sending, microphone, audio recording, account creation, or user-generated content in this Play release.
```

## Sharing

```text
The app does not automatically share emergency contacts, location, profile data, or safety history with a developer backend. Emergency calls use Android telephony when explicitly started by the user. Google Play Billing, RevenueCat, and the configured map tile provider have their own technical network behavior.
```

## Security Practices

- Data sold: No.
- Developer backend: No developer-operated backend in this release.
- Encryption in transit: do not mark blanket "Yes" for all data. Local-only data is not transmitted to a developer backend; map, Google Play Billing, and RevenueCat traffic are provider-controlled.
- Users can request data deletion: Yes. Deleting app data removes on-device data; subscription cancellation remains managed through Google Play.

## Not Used

```text
Firebase auth, cloud database, analytics, crash reporting SDK, ads, UGC, developer backend, SMS sending, microphone/audio recording.
```

## Manual Gate

Status remains PLAY_CONSOLE until the operator verifies Play Console requirements for the selected track. Internal testing may be allowed before Data Safety submission, but closed/open/production testing and production must not proceed until the submitted form matches the final build, SDK list, map provider behavior, RevenueCat setup, and store/legal copy.
