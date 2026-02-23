# Sage — Build Progress

## Status: Phase 6 complete (TestFlight pending manual setup)

## Completed
- [x] Project folder created
- [x] MD files created
- [x] Xcode project created
- [x] Folder structure scaffolded
- [x] SageApp.swift entry point with AppState
- [x] ContentView with TabView skeleton (Home, Search)
- [x] Build succeeds on iOS 26 simulator
- [x] Swift models: Thinker, CoreIdea, Quote, SystemPrompt, Category
- [x] SwiftData model: ChatMessage (thinkerId, role, content, timestamp)
- [x] ThinkerService: loads bundled JSON, filter by category, search
- [x] 5 thinker JSON files (Marcus Aurelius, Charlie Munger, Ada Lovelace, George Orwell, Carl Jung)
- [x] Portrait imageset placeholders in Assets.xcassets/Portraits/
- [x] SwiftData ModelContainer wired into SageApp
- [x] ThinkerService injected via environment
- [x] ThinkerCardView shared component with Liquid Glass
- [x] HomeView: featured thinker card + category grid
- [x] CategoryView: thinker grid filtered by category
- [x] ThinkerProfileView: bio, core ideas, quotes, chat button (placeholder)
- [x] SearchView: searchable filter with empty state
- [x] Navigation wired: Home → Category → Profile, Search → Profile
- [x] Liquid Glass applied: cards, profile panels, quote cards, category cards, chat button
- [x] SQL migration: profiles + usage tables, RLS policies, auto-create profile trigger
- [x] Edge Function: chat (auth, rate limit, Claude API streaming)
- [x] Edge Function: usage (returns remaining messages for today)
- [x] Supabase config.toml
- [x] SupabaseConfig: URL, anon key, auth/functions URL helpers
- [x] KeychainService: save/load/delete tokens securely
- [x] AuthService: Sign in with Apple, email sign-in/sign-up, sign out, session restore, token refresh
- [x] OnboardingView: 3-page walkthrough with Continue/Get Started buttons
- [x] SignInView: Sign in with Apple + email/password form
- [x] AppState persists onboarding completion in UserDefaults
- [x] ContentView gates on onboarding → auth → main app
- [x] SageApp restores auth session on launch

## Needs manual setup
- [ ] Create Supabase project at supabase.com
- [ ] Run migration SQL in Supabase SQL editor
- [ ] Enable Sign in with Apple + email auth providers in dashboard
- [ ] Set secrets: `ANTHROPIC_API_KEY` via `supabase secrets set`
- [ ] Deploy Edge Functions via `supabase functions deploy`
- [ ] Test chat function end-to-end with curl

## In progress
- Nothing yet

- [x] ChatService: calls Supabase Edge Function, parses Anthropic SSE stream, fetches usage
- [x] ChatViewModel: @Observable, SwiftData load/save, inserts opening message on first visit
- [x] ChatView: scrolling message list, glass thinker bubbles, solid accent user bubbles, streaming indicator, remaining count, text input bar
- [x] ChatDestination: typed navigation value
- [x] Profile → Chat wired via NavigationLink(value:)
- [x] navigationDestination(for: ChatDestination.self) in both tabs

- [x] PortraitView: shared component with SF Symbol fallback for missing portraits
- [x] ThinkerCardView, FeaturedThinkerCard, ThinkerProfileView use PortraitView
- [x] HomeView: glass placeholder tile while thinkers load
- [x] CategoryView: ContentUnavailableView when no thinkers in category
- [x] ChatView: animated typing indicator (3-dot bounce) before stream begins
- [x] ChatView: rate limit wall (ContentUnavailableView) when 0 messages remain
- [x] ChatView: orange glass error banner for network/API errors
- [x] ChatView: remaining count turns orange when ≤ 5
- [x] App icon: light (indigo), dark (near-black + lavender), tinted (white) variants

## Needs manual setup to ship
- [ ] Add Supabase URL + anon key to SupabaseConfig.swift
- [ ] Deploy Supabase backend (migration + Edge Functions)
- [ ] Re-enable onboarding + auth gating in ContentView
- [ ] Add portrait photos to Assets.xcassets/Portraits/
- [ ] Archive and upload to TestFlight via Xcode Organiser

## Decisions log
- Using Supabase for backend (auth + edge functions + rate limiting)
- claude-sonnet-4-6 for chat (best quality/cost balance)
- Local JSON for thinker data (fast, no API needed for browsing)
- SwiftData for local chat history
- No Supabase Swift SDK — using URLSession against REST API directly (zero dependencies)
- Onboarding completion persisted in UserDefaults; auth tokens in Keychain
