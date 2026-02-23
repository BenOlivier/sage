# Sage — Thinker Data Schema

## JSON structure for each thinker

{
  "id": "marcus-aurelius",
  "name": "Marcus Aurelius",
  "category": "philosophy",
  "years": "121–180 AD",
  "descriptor": "Stoic Emperor & Philosopher",
  "bio": "Three paragraphs covering life, context, legacy.",
  "coreIdeas": [
    { "title": "The Dichotomy of Control", "body": "..." },
    { "title": "Impermanence", "body": "..." }
  ],
  "quotes": [
    { "text": "...", "source": "Meditations" }
  ],
  "systemPrompt": {
    "identity": "You are Marcus Aurelius...",
    "worldview": "Your philosophical positions are...",
    "voiceStyle": "You speak in measured, reflective prose...",
    "knowledgeBoundary": "You have no knowledge of events after 180 AD...",
    "openingMessage": "..."
  }
}

## Categories
- philosophy
- business-investing
- technology-science
- literature-ideas
- psychology-mind

## Portrait images
Named to match thinker id: marcus-aurelius.jpg
Stored in Assets.xcassets/Portraits/
