# boop. — product context

> Inferred from the owner's written brief (Phase 1 kickoff); no separate interview was run. Assumptions are marked *(assumed)*.

## What it is
**boop.** by **lowxp.club** — a cross-platform Flutter app (Android, iOS, lightweight Web; id `club.lowxp.boop`) for neighbourhood pet and stray care. People "boop" (scan) a pet tag to log a sighting or feeding, see who is nearby, follow the pack's feed, raise an SOS, and learn care basics.

Tagline: **boop a tag. look out for the pack.**

## Who uses it
Neighbours, caretakers and pet owners checking in on local animals — often outdoors, one-handed, at dusk on a walk or evening feeding round *(assumed scene, used to justify Dusk as default)*.

## Voice
Playful, cozy, a little nostalgic. Scanning is "booping": BOOP A TAG, LAST BOOPED 40M AGO, 14 BOOPS THIS WEEK, NEW BOOP LOGGED. Lowercase wordmarks with a pastel pink terminal period; uppercase, widely tracked mono HUD labels.

## Brand commitments (pinned by the brief)
- lowxp.club studio family: sibling apps *orikiri* and *pastel chalk*. Signatures: vertical kana accents (ようこそ, みまもり), blinking pink cursor, tiny 4-point pixel stars, "by lowxp.club".
- Dusk (default) and Warm Paper (toggle) palettes with fixed hex values.
- Components: DitherGradientBackground, OffsetTactileButton, HudCard, PixelProgressBar.
- Mascots: PS1-style low-poly cat/dog illustrations later; pixel-art silhouettes as fallback.

## Honesty rules
Features ship in phases. Until a feature is real, its surface must say so plainly and must never show invented live data (no fake pets, distances, boop counts or streaks above zero).

## Phases
Phase 1 = scaffold, design system, splash, four-tab shell. Phase 2 = Supabase schema, row level security, location privacy and accounts (email code, Google, browse as guest). Scanner, map, feed, SOS, community and tips UI arrive later.

## Location privacy
Where an animal was seen is sensitive: it can lead people to animals, and to the people who feed them. The database, not the app, enforces these rules: coordinates older than 72 hours are never returned and are cleared; only verified caretakers see exact pins; everyone else, guests included, sees an approximate spot within about 200 m. Copy must never imply more precision than the viewer has. Details: [docs/tracking/research/location-privacy.md](docs/tracking/research/location-privacy.md).
