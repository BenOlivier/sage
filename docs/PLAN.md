# Sage — Build Plan

## Phase 1: Data Layer
> Goal: Models, JSON data, and services so the app has content to display.

- [x] **1.1** Create Swift models — `Thinker`, `CoreIdea`, `Quote`, `SystemPrompt`, `Category` (in `Core/Models/`)
- [x] **1.2** Create SwiftData model — `ChatMessage` with thinkerId, role, content, timestamp (in `Core/Models/`)
- [x] **1.3** Build `ThinkerService` — loads and decodes bundled JSON, provides filtered/sorted access (in `Core/Services/`)
- [x] **1.4** Write first 5 thinker JSON files (in `Data/Thinkers/`):
  - Marcus Aurelius (philosophy)
  - Charlie Munger (business-investing)
  - Ada Lovelace (technology-science)
  - George Orwell (literature-ideas)
  - Carl Jung (psychology-mind)
- [x] **1.5** Add placeholder portrait images to `Assets.xcassets/Portraits/`

## Phase 2: Browse Experience
> Goal: Users can explore thinkers by category and read their profiles.

- [x] **2.1** Build Home screen — featured thinker card + category grid (in `Features/Home/`)
- [x] **2.2** Build Category view — grid of thinker cards filtered by category (in `Features/Category/`)
- [x] **2.3** Build Thinker Profile — bio, core ideas, quotes, "Chat with [name]" button (in `Features/Profile/`)
- [x] **2.4** Build Search — filter thinkers by name, category, keywords (in `Features/Search/`)
- [x] **2.5** Wire up navigation — Home → Category → Profile, Search → Profile
- [x] **2.6** Apply Liquid Glass — `.glassEffect()` on thinker cards, quote cards, profile panels

## Phase 3: Supabase Backend
> Goal: Auth and rate-limited chat endpoint are live.

- [x] **3.1** Set up Supabase project — create `profiles` and `usage` tables per ARCHITECTURE.md
- [ ] **3.2** Configure auth — enable Sign in with Apple + email providers *(manual — Supabase dashboard)*
- [x] **3.3** Write Edge Function (`functions/chat/`) — receives thinkerId + message + history, checks rate limit, calls Claude API, streams response
- [x] **3.4** Add RLS policies — users can only read/write their own profile and usage rows
- [ ] **3.5** Test Edge Function end-to-end with curl *(after deploy)*

## Phase 4: Auth in iOS
> Goal: Users can sign in and the app knows who they are.

- [x] **4.1** Build `AuthService` — Supabase REST API via URLSession, Sign in with Apple, email auth, session restore (in `Core/Services/`)
- [x] **4.2** Build Onboarding flow — 3 screens explaining the app, ending with sign-in (in `Features/Onboarding/`)
- [x] **4.3** Update `AppState` — drive root view based on `isAuthenticated` and `hasCompletedOnboarding`
- [x] **4.4** Update `ContentView` — show Onboarding or TabView based on AppState

## Phase 5: Chat
> Goal: Users can have AI conversations with thinkers.

- [x] **5.1** Build `ChatService` — calls Supabase Edge Function, handles streaming response, manages rate limit count (in `Core/Network/`)
- [x] **5.2** Build Chat screen — message list, text input, thinker's opening message on first visit (in `Features/Chat/`)
- [x] **5.3** Integrate SwiftData — save/load `ChatMessage` per thinker, one thread per thinker
- [x] **5.4** Wire Profile → Chat — "Chat with [name]" button opens chat
- [x] **5.5** Show remaining messages counter — fetch on launch, decrement after each send
- [x] **5.6** Apply Liquid Glass to chat — glass bubbles for thinker, solid accent for user

## Phase 6: Polish & Ship
> Goal: App feels finished and is ready for TestFlight.

- [x] **6.1** Final Liquid Glass pass — consistent .glassEffect() across all cards, panels, input, error banner
- [x] **6.2** Empty states — search (ContentUnavailableView), category (no thinkers), rate limit wall in chat
- [x] **6.3** Error handling — orange tinted glass error banner in chat, rate limit 429 handled distinctly
- [x] **6.4** Loading states — glass placeholder on Home while thinkers load, typing indicator in chat, portrait fallback
- [x] **6.5** App icon — light/dark/tinted 1024×1024 icons (indigo background, brain SF Symbol)
- [ ] **6.6** TestFlight build *(manual — requires Apple Developer account, signing, and archive)*

---

## Order of operations

```
Phase 1 (Data) → Phase 2 (Browse) → Phase 3 (Backend) → Phase 4 (Auth) → Phase 5 (Chat) → Phase 6 (Polish)
```

Phases 1–2 are fully offline — no backend needed. This lets us build and iterate on the entire browse experience before touching Supabase. Phase 3 can be done in parallel with Phase 2 if desired.
