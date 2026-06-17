# 2MinsBreak

2MinsBreak is a lightweight SwiftUI micro-break app for iOS and macOS. It gives users quick, swipeable content across three short distraction feeds:

- YouTube Shorts/Reels
- 60-word news briefs
- Indian comedy memes

The app is fully client-side. It uses native Swift networking, RSS parsing, public JSON feeds, and embedded web/video playback without a backend.

## Platforms

- iOS 17+
- macOS 14+
- SwiftUI
- Swift 5.10+
- Single multiplatform Xcode target

## Features

### Shorts

- First-run genre preference picker
- Preference-aware YouTube Shorts search
- Infinite-style loading with YouTube `nextPageToken`
- One-card-per-swipe vertical paging
- Embedded YouTube playback in a liquid glass card
- Tap to mute/unmute

### Market Brief

- First-run genre and location picker
- India-specific feeds from:
  - The Hindu
  - The Times of India
- Google News RSS fallback and continuation-style query variants
- 60-word summaries generated on-device
- Image-first liquid cards
- One-card-per-swipe news navigation
- In-app Safari on iOS, default browser on macOS

### Memes

- Indian comedy meme feed using public meme JSON sources
- 9GAG fallback
- Seen-meme filtering via `UserDefaults`
- Randomized/deduped feed
- Image and playable video support
- Native `ShareLink`

## Architecture

The project follows Clean Architecture with MVVM.

```text
2MinsBreak/
└── Sources/
    ├── Domain/
    │   ├── Entities/
    │   └── UseCases/
    ├── Data/
    │   ├── Network/
    │   └── Repositories/
    └── Presentation/
        ├── Features/
        ├── Navigation/
        ├── Platform/
        └── Theme/
```

Layer rules:

- `Domain`: pure Swift models, protocols, and use cases
- `Data`: URLSession, RSS parsing, API/repository implementations
- `Presentation`: SwiftUI views, `@Observable` ViewModels, platform-specific UI wrappers

## Setup

1. Open `2MinsBreak.xcodeproj` in Xcode.
2. Select the `2MinsBreak` scheme.
3. Run on an iOS simulator or `My Mac`.

The app builds without third-party dependencies.

## YouTube API Key

The app reads the YouTube key from `YOUTUBE_API_KEY` in the app Info.plist.

If you rotate the key, update:

```text
-MinsBreak-Info.plist
```

Recommended Google Cloud settings:

- Enable YouTube Data API v3.
- Restrict the API key to the app bundle identifier.
- Restrict allowed APIs to YouTube Data API v3.

## App Icon and Theme

The app icon is generated from the provided 2 Minute Break logo and stored in:

```text
2MinsBreak/Assets.xcassets/AppIcon.appiconset/
```

The shared liquid palette and glass UI helpers live in:

```text
2MinsBreak/Sources/Presentation/Theme/LiquidTheme.swift
```

## Verification

Useful local build commands:

```sh
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild \
  -scheme 2MinsBreak \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  build
```

```sh
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild \
  -scheme 2MinsBreak \
  -destination 'platform=macOS' \
  build
```

## Web Download Page

The static landing page lives in:

```text
Web/index.html
```

It follows the app's liquid blue/orange visual theme and uses the generated app icon from the asset catalog.

The local macOS release artifact is:

```text
Web/releases/2MinsBreak-macOS-v1.0.0.dmg
```

Open `Web/index.html` in a browser to preview the download page.

## Notes

- All content is fetched on-device.
- Public feeds can rate-limit or change schema.
- 9GAG is used as a fallback because its public frontend endpoints can block automated requests.
- Seen meme IDs are stored locally so users see fresher memes over time.
