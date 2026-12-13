# Historical source

`flutter-legacy/` is the former root `app/` copy. It predates the current account-isolation, privacy and backend fixes. Use `../apps/flutter/` for all Flutter development and releases.

`editor-settings/` preserves the original editor configuration, including its unresolved merge conflict. The active root `.vscode/` configuration is repaired.

`root-package-lock.json` was an orphaned root lockfile. The web app and backend each retain their own package manifest and lockfile in their respective folders.

These files are preserved as reference; nothing in this folder is an active build target.
