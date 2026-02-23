# Sage — AI Thinker Companion

## What this app is
Sage is an iOS app that brings history's greatest thinkers to life. Users can browse thinkers by category, read their bio and core ideas, explore their famous quotes, and have AI-powered conversations with them — receiving responses in that thinker's authentic voice, worldview, and style.

## Tech stack
- **iOS:** SwiftUI, iOS 26, Liquid Glass UI
- **Backend:** Supabase (Auth, Database, Edge Functions)
- **AI:** Anthropic Claude API (claude-sonnet-4-6) via Supabase Edge Function
- **Data:** Local JSON files per thinker, bundled with the app

## Project structure
```
Sage/
├── iOS/Sage/               ← Xcode project
│   ├── App/
│   ├── Features/
│   │   ├── Onboarding/
│   │   ├── Home/
│   │   ├── Category/
│   │   ├── Profile/
│   │   ├── Chat/
│   │   └── Search/
│   ├── Core/
│   │   ├── Models/
│   │   ├── Services/
│   │   ├── Network/
│   │   └── Extensions/
│   ├── Data/Thinkers/      ← JSON files
│   └── Resources/
└── Backend/
    └── supabase/
        ├── functions/chat/
        └── migrations/
```

- `sage/` — Main app source
  - `sageApp.swift` — App entry point (`@main`)
  - `ContentView.swift` — Root view
  - `Assets.xcassets/` — Asset catalog
- `sage.xcodeproj/` — Xcode project (do not edit manually)

## Architecture decisions
- API key lives on Supabase Edge Function only — never in the iOS app binary
- Rate limiting handled server-side: 20 messages/day free tier, tracked in Supabase
- Thinker data is bundled locally (no API call needed for browsing)
- Chat history stored locally in SwiftData
- Auth via Supabase (Sign in with Apple + email)

## Code style
- SwiftUI only — no UIKit unless absolutely unavoidable
- MVVM architecture — Views, ViewModels, Models cleanly separated
- Each feature is self-contained in its Features/ folder with its own ViewModel
- Use async/await throughout — no completion handlers
- Liquid Glass: use .glassEffect() for cards and panels, let system handle nav bars and tab bar
- No third-party dependencies unless absolutely necessary

## Current build status
See PROGRESS.md

## In scope (MVP)
- Onboarding (3 screens)
- Home screen with featured thinker and category grid
- Category view with thinker grid
- Thinker profile (bio, core ideas, quotes)
- Chat with AI thinker
- Search
- Supabase auth
- Rate limiting (20 messages/day)

## Out of scope (do not build)
- Saved/favourite quotes
- Push notifications
- Social sharing
- Debate mode
- Voice
- Subscription billing
- iCloud sync

## Build & Run

```bash
# Build
xcodebuild -project sage.xcodeproj -scheme sage -sdk iphonesimulator -configuration Debug build

# Run tests (when added)
xcodebuild -project sage.xcodeproj -scheme sage -sdk iphonesimulator -configuration Debug test
```

## Conventions

- SwiftUI for all UI
- Swift 5 language version
- Bundle ID: `com.benolivier.sage`
- Use the `swiftui-skills` skill when building UI to follow Apple-native patterns
