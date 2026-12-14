# Saathi website

Use Node 22 or 24. Run `npm ci --legacy-peer-deps` and `npm run build` from apps/web. Serve only the generated build directory at the domain root over HTTPS. Enable directory indexes and avoid single-page redirects. Each page works without JavaScript. Use `python3 -m http.server 43871 --bind 127.0.0.1 -d build` for a local preview.

## Before publication

- Review the public contact address and confirm support mailbox and host log retention. Confirm disclosures against all distributed Android builds and any older server records.
- Test /privacy/ and /delete-account/ without signing in. Enter their public URLs in Play Console. Configure and test the app’s privacy link separately.
- Test the email workflow with a disposable account. Verify ownership before action. Remove associated server records and Firebase identity using the approved account deletion process. Confirm completion to the requester and explain any retained records. Never request passwords or codes. Email requests cannot erase device storage remotely.
- Verify in-app deletion independently. The website does not implement the app backend.
- Update the Google Play call to action after the store listing becomes public.
