# Flutter Deep Linking Sample

This repository shows a simple Flutter-to-Flutter deep linking flow using two apps inside one repo:

- `app_a`: sender app
- `app_b`: receiver app

The idea is simple:

- `app_a` opens links like `appb://open/home`
- `app_b` listens for that deep link
- `app_b` parses the URI and opens the correct screen

This is a good starter repo if you want to learn deep linking or copy the setup into your own Flutter apps.

## What This Repo Demonstrates

- Opening another app from Flutter
- Receiving a custom URL scheme in Flutter
- Handling cold start deep links
- Handling warm start deep links
- Routing screens based on URI path and query parameters
- Keeping two Flutter apps in one Git repository

## Packages Used

- `url_launcher` in `app_a`
- `app_links` in `app_b`

## Project Structure

```text
deeplinks/
  app_a/   -> sender app
  app_b/   -> receiver app
```

## How It Works

### Sender app (`app_a`)

The sender app builds and launches deep links such as:

```text
appb://open/home
appb://open/offers
appb://open/profile
appb://open/list/1
appb://open/custom?title=Hello
```

Important file:

- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_a/lib/main.dart`](/Users/newton/Desktop/flutter_projects/deeplinks/app_a/lib/main.dart)

This file contains:

- sample buttons for different deep links
- URI creation logic
- `url_launcher` integration
- fallback behavior if App B is not installed

### Receiver app (`app_b`)

The receiver app listens for incoming links and converts them into routes.

Important file:

- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_b/lib/main.dart`](/Users/newton/Desktop/flutter_projects/deeplinks/app_b/lib/main.dart)

This file contains:

- `AppLinks()` setup
- `getInitialLink()` for cold start handling
- `uriLinkStream` for warm start handling
- route parsing logic in `onGenerateRoute`

## Files You Can Copy To Your Own Project

If you want to reuse this code in your own apps, these are the most useful files to look at.

### For the sender app

Copy or adapt these:

- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_a/lib/main.dart`](/Users/newton/Desktop/flutter_projects/deeplinks/app_a/lib/main.dart)
- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_a/pubspec.yaml`](/Users/newton/Desktop/flutter_projects/deeplinks/app_a/pubspec.yaml)
- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_a/ios/Runner/Info.plist`](/Users/newton/Desktop/flutter_projects/deeplinks/app_a/ios/Runner/Info.plist)

What to copy from them:

- `url_launcher` dependency
- deep link launch logic
- `LSApplicationQueriesSchemes` entry on iOS so the sender can query the target scheme

### For the receiver app

Copy or adapt these:

- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_b/lib/main.dart`](/Users/newton/Desktop/flutter_projects/deeplinks/app_b/lib/main.dart)
- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_b/pubspec.yaml`](/Users/newton/Desktop/flutter_projects/deeplinks/app_b/pubspec.yaml)
- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_b/android/app/src/main/AndroidManifest.xml`](/Users/newton/Desktop/flutter_projects/deeplinks/app_b/android/app/src/main/AndroidManifest.xml)
- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_b/ios/Runner/Info.plist`](/Users/newton/Desktop/flutter_projects/deeplinks/app_b/ios/Runner/Info.plist)

What to copy from them:

- `app_links` dependency
- deep link listener logic
- Android `intent-filter`
- iOS `CFBundleURLTypes`

## Setup In Your Own Apps

### 1. Add the package

For sender app:

```yaml
dependencies:
  url_launcher: ^6.3.1
```

For receiver app:

```yaml
dependencies:
  app_links: ^6.4.1
```

Then run:

```bash
flutter pub get
```

### 2. Configure the receiver app URL scheme

In Android, add an intent filter in:

- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_b/android/app/src/main/AndroidManifest.xml`](/Users/newton/Desktop/flutter_projects/deeplinks/app_b/android/app/src/main/AndroidManifest.xml)

Example:

```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data
        android:scheme="appb"
        android:host="open" />
</intent-filter>
```

In iOS, register the URL scheme in:

- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_b/ios/Runner/Info.plist`](/Users/newton/Desktop/flutter_projects/deeplinks/app_b/ios/Runner/Info.plist)

Example:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>appb</string>
    </array>
  </dict>
</array>
```

### 3. Configure the sender app

In iOS sender app, allow querying the target scheme in:

- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_a/ios/Runner/Info.plist`](/Users/newton/Desktop/flutter_projects/deeplinks/app_a/ios/Runner/Info.plist)

Example:

```xml
<key>LSApplicationQueriesSchemes</key>
<array>
  <string>appb</string>
</array>
```

Then launch from Flutter with something like:

```dart
final uri = Uri.parse('appb://open/home');
await launchUrl(uri, mode: LaunchMode.externalApplication);
```

### 4. Listen and route inside the receiver app

In the receiver app:

- read the initial link when the app launches
- listen to the stream for links received while the app is open
- parse the URI and route based on path/query params

This sample does that in:

- [`/Users/newton/Desktop/flutter_projects/deeplinks/app_b/lib/main.dart`](/Users/newton/Desktop/flutter_projects/deeplinks/app_b/lib/main.dart)

## How To Run This Sample

Open two terminals.

Run App B first:

```bash
cd app_b
flutter pub get
flutter run
```

Then run App A:

```bash
cd app_a
flutter pub get
flutter run
```

From App A, tap any button to open App B using a deep link.

## Sample Deep Links

These links are already used in the sample:

```text
appb://open/home
appb://open/offers
appb://open/profile
appb://open/list/1
appb://open/list/2
appb://open/list/3
appb://open/payments
appb://open/cart
appb://open/settings
appb://open/custom?title=Hello%20from%20App%20A
```

## Notes

- This sample uses a custom URL scheme, not universal links or Android app links.
- If App B is not installed, App A falls back to a store URL.
- Generated folders like `build/`, `.dart_tool/`, and `Pods/` are ignored by the root Git config.

## Good Starting Point For Real Projects

If you want to build this into a production flow, the next common improvements are:

- replace the custom scheme with verified app links / universal links
- add authentication-aware routing
- support deeplink payload validation
- centralize route parsing in a separate service
- log deeplink opens for analytics

## License

Use this repo as a learning reference or starter template for your own Flutter deep linking experiments.
