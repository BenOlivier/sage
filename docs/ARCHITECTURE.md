# Sage — Architecture

## System diagram
iOS App → Supabase Edge Function → Anthropic Claude API

## Data flow for chat
1. User sends message in iOS app
2. App calls Supabase Edge Function with: { thinkerId, message, conversationHistory }
3. Edge Function checks rate limit for user in `usage` table
4. If within limit: constructs system prompt from thinker data, calls Claude API
5. Streams response back to iOS app
6. iOS app renders response, saves to SwiftData, decrements UI counter

## Rate limiting
- Table: `usage` with columns: user_id, date, message_count
- Check on every chat request server-side
- Free tier cap: 20 messages per day
- Resets at midnight UTC
- iOS app shows remaining count, fetched on app launch and after each message

## Supabase schema

### profiles
- id (uuid, FK to auth.users)
- created_at
- tier (text: 'free' | 'pro')

### usage  
- id
- user_id (FK to profiles)
- date (date)
- message_count (int)

## System prompt structure
Each thinker JSON contains a systemPrompt object with:
- identity: who they are, era, role
- worldview: core beliefs and intellectual positions
- voiceStyle: how they speak, sentence structure, vocabulary
- knowledgeBoundary: what they can/cannot know
- openingMessage: their first message when chat is opened

## iOS data layer
- Thinker JSON files bundled in app
- ThinkerService reads and decodes JSON at launch
- ChatHistory stored in SwiftData locally
- One conversation thread per thinker per user

## Liquid Glass usage
- Thinker cards: .glassEffect()
- Quote cards: .glassEffect()  
- Profile bio/ideas panels: .glassEffect()
- Chat bubbles (thinker): glass treatment
- Chat bubbles (user): solid accent colour
- Nav bars and tab bar: system default Liquid Glass
