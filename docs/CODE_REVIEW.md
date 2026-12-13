# Cleanup and code review — 14 December 2026

This review covers project boundaries, active Flutter startup/authentication, backend transport, account storage, consent/deletion, chat/community calls, backend request authorization/storage, and the Swift/web implementations. It includes static analysis and existing automated tests, plus build/runtime checks described below. It is not a certification of live services, store-policy compliance, all device behavior or third-party assets.

## Changes made

- Separated the maintained Flutter app, independent Swift app, React website and Node backend. Dependencies and lockfiles stay with their projects. Archived unreferenced alternative web entry points (`App.jsx` and `index.jsx`); the active `index.js` → `App.js` → `router/Router.jsx` chain is retained.
- Preserved previous source, QA evidence, unsigned binaries and private upload-key reset files under `archive/` and ignored `local/` folders. No keystores were deleted or printed.
- Removed the persistent local-test banner from Flutter. Moved emulator setup and optional disposable-account creation to `lib/main_local.dart`. The normal entry point no longer auto-signs into a test account.
- Kept local generated chat output labeled in the local server. The real server still uses the configured provider and production approval checks; the release process does not run the local server.
- Restricted the HTTP backend exception to loopback addresses in debug builds. Reject malformed origins, URL credentials, query strings and fragments before fetching account tokens. Added a regression check with the local override enabled so it cannot authorize a remote HTTP host.
- Updated release paths and explicitly selected `lib/main.dart`. Retained the Android package identity and version, signing-key requirement and verified HTTPS-backend requirement.
- Repaired merge-conflict markers in root editor settings; added launch configurations and a multi-project editor workspace. Made the Swift asset utility resolve paths relative to its own project.

## Findings that remain separate work

| Priority | Area | Evidence and next work |
| --- | --- | --- |
| Release blocker | Android signing | `apps/flutter/android/key.properties` is absent. The accepted Play upload key/reset status must be resolved before generating a signed update. Private reset material is preserved under `local/releases/`. |
| Release blocker | Production backend | No verified deployment/configuration has been supplied. The local server returns simulated AI responses. Deploy/review the real API, configure the HTTPS origin, provider, privacy/contact/retention data and moderation, and run synthetic live auth/deletion checks. |
| High | Native Swift identity and HTTP | `Views/Pages/LoginView.swift` only collects a name; `ChatView.swift` and `CommunityView.swift` use shared caller IDs. `Services/ChatService.swift` and `CommunityService.swift` send unauthenticated requests to the old Render API. This app needs real auth, derived account IDs, bearer tokens and the current backend contract before release. |
| High | Native Swift feature parity | `Views/Pages/JournalView.swift` displays example entries and has an empty submit action. The Swift app does not inherit Flutter's account-scoped journal, reporting/consent, privacy/deletion or moderation flows. Handle these as a separate native implementation task. |
| High | Website credentials/data boundary | `apps/web/src/pages/Chat.jsx` constructs a Gemini client in the browser with a build-time API key. That key is public in a shipped browser bundle. Move AI calls behind an authenticated server before enabling this feature with a real provider secret. |
| High | Firebase project boundaries | `apps/web/src/firebase.js` uses `mental-health-48a45`; the native Swift plist uses `mental-health-app-4ddfc`; Flutter/backend use `saathi-9c122`. Do not assume accounts, rules or deletion cover all three projects. Decide the intended identity/data boundaries and migrate deliberately. |
| Follow-up | Flutter framework updates | The active app has 47 informational lint notices, chiefly deprecated Flutter APIs. No analyzer errors or warnings were found. Handle these in a focused maintenance change rather than a layout-changing rewrite during folder cleanup. |
| Follow-up | Remote assets and device QA | Audio/images and quotes depend on external hosts. Verify reachability, usage rights, offline behavior, accessibility, sign-in certificates and feature behavior on real Android/iOS devices. |

## Existing protections retained

The Flutter service obtains the signed-in Firebase UID and bearer token, rejects conflicting owners, and uses request deadlines. Journal/buddy secure storage is scoped to the account. Assessment completion validation and score boundaries remain covered by tests. Backend middleware verifies tokens with revocation checking and pins the Firebase project; write transactions enforce account-deletion barriers. Community content starts pending; moderator routes require configured moderator IDs. Account deletion remains an explicit recent-auth operation with server acknowledgment.

These are code-level observations. Emulator/unit tests do not prove the current production deployment uses this source, that historical data is covered, or that moderation is staffed.

## Verification

- Active Flutter analysis: no errors or warnings; 47 informational notices.
- Flutter regression tests: 19 passed, including unsafe-origin rejection with the development override enabled.
- Backend unit/API tests: 8 passed. These use local synthetic test data, not the production database.
- Shell scripts and active JSON configuration validated. Both Xcode project files parse successfully.
- Release preflight correctly stops on the missing accepted upload-key configuration.

Build and simulator results from this cleanup are recorded in `CLEANUP_VALIDATION.md`. The active React entry point and feature code were preserved; unreferenced alternative entry points were archived. Its dependencies are not installed here, so a website production build was not run. The independent Swift project was structurally validated, not certified as a production-ready app.
