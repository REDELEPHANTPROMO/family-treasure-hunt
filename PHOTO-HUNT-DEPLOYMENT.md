# Family Games v3.12 — Mystery Photo Hunt

**Deployment is pending approval.** This patch contains new or modified files only.

## Game
- Treasure Hunt > Mystery Photo Hunt. Quizmaster creates a room, adds 2–12 close-up JPEG photos and up to 3 optional hints per photo.
- Private invitation code for 2–8 players/teams. Internet required for multiplayer. No QR printing or paid AI service.
- Treasure Race uses a per-player shuffled route; Round by Round uses identical photos, with Quizmaster-controlled advancement.
- Default +10 accepted, −2 per revealed hint, −1 rejected submission, +2 first accepted finder in round mode (earliest correct submission time). Skip awards no discovery points; deductions already spent remain. Three attempts per photo. Scores/timing are server-authoritative.
- Quizmaster reviews side-by-side images, pauses/resumes, broadcasts extra free hints, advances rounds, finishes and announces winner.
- Same browser can resume using private device tokens saved locally; no host token in invitations.
- Photo JPEG recompression strips metadata in ordinary client usage. Server checks size, dimensions and EXIF marker. Evidence is removed after review. Original images stay private to the game. Host can delete the room and all images; access expires at 24 h, and expired data is purged on new-room creation.
- Room limit 20 concurrent; max 60 images per room, 95,000 chars per compressed image. Existing Supabase quotas apply. No new paid services.
- Current scores, profiles and other game tables are untouched. Photo Hunt has its own leaderboard rather than adding points to lifetime family profiles.

## Deployment order
1. Review and apply only `supabase/photo-hunt-schema.sql` on the existing Family Games Supabase project after approval. Dedicated RLS-enabled tables + service-role-only access. No change to previous tables or functions.
2. Deploy a **new** Edge Function named `photo-hunt`, entrypoint `index.ts`, include `engine.mjs`. Use custom per-room capability authentication (`verify_jwt=false`) because Family Games users may be guests. CORS restricted to the existing GitHub Pages origin. Service role key is available only as an Edge Function secret.
3. Verify server create/join, unauthorized reads, scoring, duplicate requests, delete temporary test room and verify storage cleanup. Check advisors and free-tier usage before site publication.
4. Publish only the seven frontend files (`app.js`, `index.html`, `sw.js`, `photo-hunt.html`, `photo-hunt.css`, `photo-hunt.js` and optionally this deployment note); backend source can be retained in repository for version control. No API keys in frontend. Verify GitHub Pages deployment.
5. Test real phone cameras (Android/iOS) and multiple individual devices while online. Close and reopen the existing installed app after deploying to pick up the v3.12 offline shell.

## Verification completed before deployment
- Node syntax checks: frontend, service worker, rules engine, edge handler (JS-compatible TypeScript file).
- Rule tests: permissions, private clue info, scoring/hints/rejections, both modes, timing, pause/resume, first finder bonus, final scores.
- Mocked Edge Function + REST datastore: concurrency, idempotency, image permissions, host-only approval, deletion.
- Simulated client workflow: host creates, uploads, two players join, hint, photo, review, advance, winner, resume and delete.
- Not yet tested against actual deployed Supabase or a physical phone camera. No production deployment performed.
