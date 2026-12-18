# iToosa → miToosa design ideas and brand direction

## Finding
miToosa's Aetheric Pulse system (`lib/theme/`) is already richer than iToosa's
(`iToosa/Core/DesignSystem`), which is mostly system colours with a soft blue/purple
primary. There is no iToosa visual language that beats it, so the brand direction is to
**keep Aetheric Pulse** (dark glass, blue→purple gradient, cyan/pink/amber accents) and
extend it with the reward and motion pieces iToosa has and miToosa lacks.

## Brand direction (decided on Navid's behalf)
"Calm focus, bright rewards": quiet glass surfaces during play, saturated colour and
motion only at reward moments (correct answer, level/world complete, streak, achievement).

## Ideas to bring over (ordered)
1. Confetti burst on level and world completion (`ConfettiView`).
2. World-complete celebration screen (`WorldCompleteView`), pairs with themed worlds (#92).
3. Streak badge and coin HUD components (`StreakBadgeView`, `CoinHUDView`).
4. Achievement toast (`AchievementToastView`) — miToosa has `feedback_toast.dart` to extend.
5. Colour-blind-safe shape palette review: compare iToosa `shape*` colours against
   `ShapeColor` and confirm red/green pairs are never the only distinguisher.
6. Motion tokens (durations/curves from `Animations.swift`) in `design_tokens.dart`,
   all honouring the reduced-motion setting from BL-36.

## Not worth porting
System-adaptive colours, spacing and radii: miToosa's tokens already cover these.

## Next step
Generate the visual brand sheet (logo lockup, palette, type, component states) in Stitch
once the reward components above exist, so it documents real screens.
