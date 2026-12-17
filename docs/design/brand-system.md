# miToosa brand system (Aetheric Pulse)

Source of truth is `lib/theme/aetheric_pulse_dark.dart` and `design_tokens.dart`; this
file is the readable summary and the input for generating a visual sheet in Stitch
(`upload_design_md`).

## Direction
**Calm focus, bright rewards.** Quiet dark-glass surfaces while thinking; saturated colour
and motion only at reward moments (correct answer, run results, achievements). Every
animation must respect reduced motion (`MiToosaAccessibility.prefersReducedMotion`).

## Colour
| Role | Token | Hex |
|---|---|---|
| Surface | `surface` / `surfaceMid` / `surfaceEdge` | #0A0D17 / #0E1220 / #060810 |
| Brand | `brandBlue` / `brandPurple` | #3B82F6 / #A855F7 |
| Text | `onSurface` / secondary / meta / muted | #FFFFFF / #D1D5DB / #9CA3AF / #6B7280 |
| Accents | cyan / pink / amber / orange / emerald | #22D3EE / #EC4899 / #FACC15 / #FB923C / #34D399 |
| Glass | fill / border / active border | white 8% / white 12% / blue 55% |
Primary gradient: blue → purple. Success = emerald, error = pink.

## Shape and spacing
Radii: chip 10, well/small card 16, card 24, hero card 32, hero 40, pill 999.
Minimum tap target: `AethericPulseDark.minTapTarget`.

## Components
GlassCard, PrimaryButton, StatPill, TrackTile/FeaturedTrack, ProgressRing, FeedbackToast,
ConfettiBurst (new), realm section headers (new), game-mode cards (new).

## Reward moments
| Moment | Treatment |
|---|---|
| Correct answer | FeedbackToast, emerald |
| Run results with a new best or ≥80% correct | ConfettiBurst + score headline |
| Realm cleared | Realm-complete dialog with confetti, shown once per realm |
| Streak milestone (3, 7, 14, 30…) | Streak pill pulses three times |

## Accessibility rules
Colour never the only signal (shape colour codes exist); 44pt targets; Semantics labels on
custom controls; motion off when requested.

## Open item
Stitch needs to be signed in before a visual sheet can be generated (the connector refused
authentication in the session that wrote this).
