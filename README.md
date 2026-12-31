<picture>
  <source media="(prefers-color-scheme: dark)" srcset="attachments/banner-dark.png">
  <img src="attachments/banner-light.png" alt="Quick Chat: open a WhatsApp chat without saving the contact" width="1280">
</picture>

# Quick Chat

Type a phone number on your home screen, tap **Open**, and you are in that WhatsApp chat. No contact to save first.

| Platform | App | Home-screen widget |
|---|---|---|
| Android 8.0+ | Working | Working |
| iOS | Not tested yet | Designed, not built yet |

## Android widget

![The Android widget in light and dark: empty, typing, ready and full](attachments/android-widget.png)

1. Long-press the home screen, choose **Widgets**, and drag **Quick Chat** out.
2. Type the country code and the number, e.g. `94771234567`. The `+` is already there.
3. Tap **Open**, which turns green once the number is long enough.

Android widgets can't show a keyboard, so the widget has its own number pad. To paste a number, tap the number box and the app opens with a normal text field.

## App

![The app screen in light and dark: empty, ready, invalid number and could not open](attachments/app-screen.png)

The app does the same job, and also accepts pasted numbers such as `+94 77 123 4567` or `0094771234567`.

## iPhone widget (planned)

![Design of the iPhone widget in light, dark and single tint](attachments/ios-widget.png)

## Which numbers work

- 7 to 15 digits, starting with the country code. Local numbers starting with a single `0` are rejected.
- Numbers with a bracketed zero, like `+44 (0) 20…`, are rejected, because guessing wrong would open a stranger's chat.
- Quick Chat doesn't check whether the number is on WhatsApp. WhatsApp tells you that when it opens.

## Privacy

Quick Chat never reads your contacts and has no server or analytics. The number you type in the widget stays on your phone until you clear it. Tapping **Open** passes the number to WhatsApp through a `https://wa.me/<number>` link. If WhatsApp isn't installed, that link opens in your browser.

## Build it

You need Flutter with Dart 3.13.3 or newer, and the Android SDK.

```bash
flutter pub get
flutter run
```

To build an APK, which lands in `build/app/outputs/flutter-apk/`:

```bash
flutter build apk --release
```

Release builds are signed with the key described in `android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`), which is never committed. Without that file they fall back to the debug key, so don't publish those.

## Tests

```bash
flutter analyze
flutter test
```

The widget's number rules are in Kotlin and have their own tests:

```bash
cd android && ./gradlew :app:testDebugUnitTest
```

## Changelog

[CHANGELOG.md](CHANGELOG.md) is generated from commit messages by [git-cliff](https://github.com/orhun/git-cliff) (`brew install git-cliff`), so don't edit it by hand. Commits follow [Conventional Commits](https://www.conventionalcommits.org): `feat`, `fix`, `perf` and breaking changes are listed, everything else is left out.

To refresh it:

```bash
git-cliff -o CHANGELOG.md
```

For a release, set the version in `pubspec.yaml`, then:

```bash
git-cliff --tag v0.2.0 -o CHANGELOG.md
git add pubspec.yaml CHANGELOG.md
git commit -m "chore: release v0.2.0"
git tag v0.2.0
```

## Code layout

| Path | What is there |
|---|---|
| `lib/domain` | Number rules for the app |
| `lib/data/services` | Opening WhatsApp, and receiving a number from the widget |
| `lib/ui` | Theme, app screen and its view model |
| `android/app/src/main/kotlin` | Android widget |

---

Quick Chat is an independent project, not affiliated with or endorsed by WhatsApp or Meta.
