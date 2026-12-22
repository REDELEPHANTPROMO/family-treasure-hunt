# v3.13 — Photo Hunt improvements and Family Tournament
## Deployment pending approval
Update the existing **photo-hunt** Edge Function using the current unchanged `index.ts` and the modified `engine.mjs` in this patch. No schema migration; existing rooms remain compatible (old rooms default to a maximum of 10 and manual approval). Test a live one-player room and delete only the temporary test data before deploying the GitHub Pages files.
## Photo Hunt
- Start with one player or team and one photo. Maximum selectable 1–10 (not unlimited; resource and existing game limits still apply). Host is the Quizmaster, separate from players.
- Original photos and hints saved to private IndexedDB on the host device **before** upload. Bank supports 100 saved photos, edit hints, delete deliberately, choose several to add to a new room. Ordinary game deletion saves originals first; does not erase the bank. A host can recover images/hints from recent rooms as long as the room hasn't expired and the same browser has its host token. Existing expired/deleted rooms cannot be promised recoverable. Bank is device/browser-specific, not shared across devices; deleting browser data removes it.
- Players use their existing profile/guest avatar; an existing player can refresh their avatar in an old room. Avatar visible in waiting room, review and scoreboard.
- Matching camera uses HTTPS getUserMedia, rear-camera preference and a transparent original-photo overlay. Opacity control and cropped capture. Normal file/camera input remains fallback. No camera stream persists once dialog closes.
- Manual approval or conservative automatic visual comparison on Quizmaster's device. Host must keep game open; close matches are auto-approved, uncertain results are never auto-rejected. No paid AI, no guaranteed image/object recognition. One player does not receive a first-finder bonus.
## Tournament
Choose 2–10 entrants, 1–12 ordered games (repeat allowed), one point per game winner. Launch existing games, return to persistent host tournament scoreboard, confirm winner manually. Draw zero points or replay. Additional game/tiebreaker after completion. Two-player games require host to run head-to-head matches; no automatic brackets or cross-game multiplayer result integration yet. All existing games retain their current player limits and scoring. Tournament points are separate from game scores.
## Tests performed
- Rules engine: single player, old room compatibility, max 10, avatars, photo reuse/duplicate protection, mode selection.
- Synthetic image matching: aligned textured photos and modest lighting variation pass; flat/dissimilar uncertain images do not auto-approve.
- Simulated phone client: one player, saved photo/hint reuse after room deletion, avatar, automatic approval and score.
- Tournament: custom five-game series, awards, draws, winner and persistence.
- Not yet tested on live backend, phone camera or browser IndexedDB. Backend source is modified only; no production changes until user approves.
