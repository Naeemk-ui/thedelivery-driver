# The Delivery Driver app

Flutter source for the iOS and Android driver app. Build both platforms from
the same source under [Naeemk-ui](https://github.com/Naeemk-ui). Current source is
`3.9.6+57`. The last signed Android release from the UI update is `3.9.5+56`.

| App | GitHub source |
|---|---|
| Customer | [thedelivery-user](https://github.com/Naeemk-ui/thedelivery-user) |
| Seller | [thedelivery-store](https://github.com/Naeemk-ui/thedelivery-store) |
| Driver | [thedelivery-driver](https://github.com/Naeemk-ui/thedelivery-driver) |

## On the Mac

Use the same GitHub account that can access these repositories. Clone into a
new folder if an older checkout has unfinished work or a different remote.

```sh
git clone --branch main https://github.com/Naeemk-ui/thedelivery-driver.git
cd thedelivery-driver
git status --short --branch
```

For an existing clean clone, check that `origin` is `Naeemk-ui/thedelivery-driver`, then
fast-forward from GitHub.

```sh
git remote -v
git status --short --branch
git fetch origin
git switch main
git pull --ff-only origin main
```

If the pull says your branches diverged, keep the old checkout and its local
commits. Inspect their differences with
`git log --left-right --oneline main...origin/main`. Start a topic branch from
`origin/main`, cherry-pick the specific local changes you still want, and use
a pull request for review. Make future Mac and Windows changes on topic
branches, and pull the merged `main` before starting another build.

## Build and publish to the App Store

- Use Flutter **3.47.2**, CocoaPods and Xcode **26 or later** with the iOS 26
  SDK or later. Check the iOS section of `flutter doctor -v`.
- Flutter 3.47 requires **iOS 15 or later** on devices. This project uses
  CocoaPods for its native dependencies and keeps the resolved pods in
  `ios/Podfile.lock`.
- In Xcode, open `ios/Runner.xcworkspace` and select the shared `Runner` scheme.
  Use Apple Developer team `6LVL9GD9ZH` and bundle ID
  `com.thedelivery.driver-app`. Use the existing
  [App Store listing](https://apps.apple.com/za/app/id6743215798).
- Read the version in `pubspec.yaml` and check App Store Connect before archiving.
  If that build number was already uploaded for the version, pass
  `--build-number=<next unused build number>`. Use the app's existing
  entitlements and Firebase configuration.

```sh
flutter --version
flutter pub get
cd ios && pod install && cd ..
flutter analyze --no-fatal-infos
flutter test
flutter build ipa --release
```

Open the resulting archive in Xcode Organizer, or upload the IPA from
`build/ios/ipa` with Transporter. Verify the archive on TestFlight, then choose
the processed build for App Store review. Keep signing keys, certificates,
provisioning profiles and API secrets on the machines or services that use
them. If a dependency changes intentionally, review its lockfile update in
the same pull request.

[Apple SDK requirements](https://developer.apple.com/support/upcoming-requirements/requirement-20260428a)
 · [Flutter iOS release guide](https://docs.flutter.dev/deployment/ios)

## Verify signup measurement

The app records Firebase `sign_up` after the server accepts a new registration,
with `method=driver`. The event carries no contact details or document data.
Before using it as an Ads conversion, confirm `first_open` and `sign_up` arrive
on this bundle ID's Firebase iOS stream. Test in Firebase DebugView using a test
environment first. Verify the Firebase app's App Store ID is `6743215798`.
Import the matching events in Google Ads. Use installs for bidding and the
signup event for reporting until there is enough registration history.

[Firebase Analytics DebugView](https://firebase.google.com/docs/analytics/debugview)
