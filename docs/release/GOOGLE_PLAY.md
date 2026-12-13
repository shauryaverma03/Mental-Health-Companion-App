# Google Play release state

The canonical application is `apps/flutter`, package `com.company.Saathi`, version `1.0.2+8`. This cleanup did not change the package identity or publish an app.

Completed: removed the persistent local-demo banner; isolated emulator authentication in a debug entry point; preserved the standard production login; separated projects and archived duplicate source; updated scripts/editor paths; limited HTTP development exceptions to debug loopback servers; retained account privacy, reporting, deletion and signing/backend gates.

Still required before a publishable release:

1. Restore the upload key accepted by the existing Play listing and configure `apps/flutter/android/key.properties`. That file is currently absent. Upload-key reset material is preserved privately at `local/releases/upload-key-reset-2026-12-12/`; do not assume Google has accepted it.
2. Deploy and review the real API in `services/backend`. Set `SAATHI_BACKEND_URL` to its HTTPS origin. The simulator backend is local and returns simulated responses; removing its banner does not change that behavior.
3. Complete live synthetic ownership, auth, account-deletion and moderation checks. Only then set `SAATHI_LIVE_SECURITY_VERIFIED=true`. Review provider configuration and public privacy/contact/retention information using the backend README.
4. Verify Play version-code availability, Google sign-in with the Play signing certificate, privacy and deletion URLs, disclosures, community moderation and device behavior.
5. Run `./scripts/build_release.sh` from the repository root. It selects `lib/main.dart` and will refuse missing signing or unverified backend configuration. Output: `apps/flutter/build/app/outputs/bundle/release/app-release.aab`.

Older reports and binaries remain historical evidence. No new signed App Bundle, live deployment, signing reset submission or Play upload is implied by this cleanup.
