# Photo Hunt v3.31
New Treasure Race and Photo Swap use rule version 2. Existing rooms and classic Round by Round remain on version 1. No database migrations or new paid providers.

- Six-character invitation codes (letters and numbers, omitting visually confusing I/O/0/1); old ten-character codes and existing saved sessions still work.
- In Photo Swap the host participates too; equal photos per player, no own photos, independent shuffled routes. Maximum 12 original photos and 60 combined original/evidence images per room. Photos and private hints remain in the existing device photo bank.
- New race scores: accepted photograph +1, correct quiz +2, wrong quiz/hint/skips/rejected submission −1. A recovered skipped photo counts once (+1). Incorrect and skipped quiz penalties remain even if a photograph is rejected; positive quiz points tied to rejected photographs are revoked so false submissions cannot farm quiz points.
- Final speed bonus 3/2/1 for fully verified routes (optional). A skipped question does not disqualify a complete route; incomplete or rejected photos do. Time continues on question retries and skipped-photo recovery. Count-up or time limit, five-second start.
- Manual: final original-owner review; hybrid/automatic: strong local matches can be approved on the owner's device, uncertain matches are queued for owner review. No automatic rejection. The final leaderboard is provisional until outstanding proofs are judged. Manual reviewers must stay/reconnect to their game until final results.
- Challenge quiz replaces wrong questions with unused questions; Family retries same question with wrong options disabled; Photo only disables quiz. Shared existing curated deck; approximate difficulty groups. No repeated question until its deck is exhausted.
- The lightweight matcher searches shifts and scale changes, correlates luminance and edges, uses normalized colour, and refuses low-texture auto approvals. Camera indicator is guidance only. Real photographic matching varies with lighting, angle and object texture.
- Named saved selections and personal bests are device-local, not global profiles; records are separated by collection, selected photo count and quiz settings. Short codes do not replace private 256-bit device capabilities.

## Test
Run:
```
node tests/photo-race-v2.mjs
node tests/photo-match-v2.cjs
node tests/photo-ui-v2.cjs
```
These exercise server rules, matching on synthetic photos, and UI markup/code generation. Actual phone camera, live browser and cross-device behaviour still need a family test. The existing backend endpoint must be deployed with index.ts, engine.mjs, questions.mjs and race-v2.mjs before the new frontend. No changes to existing database schema.
