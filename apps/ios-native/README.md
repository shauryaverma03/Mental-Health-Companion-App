# Independent native iOS app

Open `MentalHealthCompanion.xcodeproj` in Xcode. This app uses SwiftUI and Firebase via Swift Package Manager. It is independent of `../flutter/ios/`, which belongs to the Flutter application.

This is an earlier feature port, not a production-equivalent version of the current Flutter app. Its login UI, shared caller IDs, legacy backend calls, local persistence and privacy/moderation flows need separate work before release. See `../../docs/CODE_REVIEW.md`. No Swift app identity, signing configuration or feature behavior was changed during the folder cleanup.

`fix_images.py` now resolves asset paths relative to this folder rather than a developer's old desktop path.
