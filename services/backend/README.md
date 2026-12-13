# Saathi API hardening candidate

This replacement backend is prepared because the deployed `gen-ai-g6tt` source and workspace are unavailable. It has **not** been deployed, and it does not migrate or certify the previous backend's records. Do not call this production-ready until the deployment and legacy-data checks below pass.

## Run and test

Use Node 22 or later. Run `npm ci` and `npm test` in this directory. Firebase emulator integration uses only synthetic users in project `demo-saathi-security`:

```sh
JAVA_HOME=/path/to/jdk-21-or-newer firebase emulators:exec --only firestore,auth --project demo-saathi-security --config emulator.json 'node --test test/firestore.integration.js'
```

The integration test refuses to run without localhost emulator endpoints. It exercises real Firebase Admin token verification, separate users' chat history, hidden pending content, moderator-only approval, blocks, server-only Firestore rules, a partial deletion followed by retry, and the deletion write barrier. No production accounts are deleted or queried.

## Runtime configuration

Use `.env.example` as a list of required environment variables. Never commit real credentials or paste them into chat. The service account must belong to Firebase project `saathi-9c122`. Use a Render secret file or secret environment variable. The server rejects a different service-account project and refuses emulator endpoints in production.

Production startup requires reviewed operator name, support email, retention details, privacy approval, and public Firebase web configuration for the same project. Configure Firebase Authentication's authorized domains for the actual public host. The privacy policy must also cover the old service's data, providers, backups and retention before approval.

AI remains disabled until `AI_APPROVED=true`, `AI_DATA_TERMS_REVIEWED=true`, a supported `GEMINI_MODEL`, and a secret provider key are configured. Review Gemini's data-processing/billing terms for sensitive chat information before enabling it. Prompts use system constraints and the provider's restrictive safety categories; these are not a substitute for ongoing safety evaluation. No external AI request is made by the tests.

Community remains disabled until there is a named moderator, configured `MODERATOR_UIDS`, and `MODERATION_OPERATIONS_CONFIRMED=true`. All posts/comments start pending and require approval. The `/moderation` page signs in the operator and uses role-checked API routes. Do not grant a moderator role without the account owner's approval. Pending reports are stored durably; an operator must actively review them and act. A queue alone is not an operational moderation program.

## Deploy and verify before the next AAB

1. Restore access to the original backend repository/service and database. Identify its current collections and providers. Enforce token checks there or replace it with this backend after a reviewed migration plan. Do not assign shared historic chats to new accounts. Remove or quarantine records whose owner cannot be established, through an authorized retention/deletion process.
2. Review the candidate code and run its synthetic emulator suite. Deploy to staging first using an existing authorized service account. `render.yaml` is a template, not a record of deployment. Confirm Firebase database provisioning, indexes and permissions using staging accounts.
3. Review existing Firestore rules before deploying `firestore.rules`: the candidate denies all direct client reads/writes and moves reports behind the API. Replacing live rules may break older app versions; coordinate a migration. Do not overwrite unrelated applications' rules.
4. Confirm deletion removes the actual historical backend data too. The replacement deletion endpoint only knows this candidate's `saathi*` schema. Confirm backup retention and record it in `PUBLIC_RETENTION_DETAILS`. A minimal SHA-256 marker (without the raw UID or content) remains to prevent in-flight requests from recreating deleted data.
5. Publish `/privacy`, `/terms`, and `/delete-account` only after operator review. Test deletion from the web and app using staging accounts, including cancellation, recent-auth failure, network failures and retry. Firebase web authentication requires the actual hosting domain to be authorized.
6. Verify negative tests on staging: missing/expired/revoked tokens, wrong-project tokens, forged userId, A/B isolation, reports, blocking, moderation, and deletion. Inspect the actual deployment and retention configuration.
7. Set the real HTTPS `SAATHI_BACKEND_URL` and rebuild the Android release with `scripts/build_release.sh`. The build fails if the privacy/backend configuration has not been verified. The previously signed AAB has none of these new changes and must be superseded.
8. Test the resulting bundle on a device with sign-in, privacy/account actions, assessment validation, chat/reporting and community moderation. Update Play Data safety, health-app disclosures, privacy URL and deletion URL truthfully. Trader-status declarations require accurate owner details.

## Endpoints

Public: `/health`, `/api/public-config`, `/privacy`, `/terms`, `/delete-account`.

All `/api/v1` routes require a Firebase ID token verified with revocation checking. The server pins `aud` and `iss`, derives the UID from the token, and rejects conflicting body/path IDs. Requests and tokens are not logged by this application.

- `/account` GET; `/account/consent` POST; `/account/delete` POST (recent sign-in and `DELETE` confirmation).
- `/chat/add` POST; `/chat/get/:userId/:date` GET (UTC day; up to 200 messages).
- `/community/create`, `/community/addComment/:userId` POST; `/community/get` and `/community/get/:userId` GET.
- `/blocks`, `/reports` POST.
- `/moderation/reports` GET; `/moderation/content`, `/moderation/review` POST (configured moderator only).

Account deletion is deliberately a request-time operation, never a destructive migration script. Local tests do not operate on the live database. All writes use a per-account transaction barrier to prevent resurrection while deletion is in progress. Partial failures leave identity intact for reauthentication and retry.

User-report removal restricts the reported account from ordinary API features; account deletion remains accessible. AI-report removal redacts the reported response. Moderation actions are auditable on the report record. The operator must establish report-review coverage, escalation and appeals before enabling community. No real operator role or user restriction was created during development.
