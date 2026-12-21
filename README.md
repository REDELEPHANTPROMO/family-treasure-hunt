# The Sharpe Family Treasure Hunt
A static, mobile-first party game for one shared phone or two independent phones. No accounts, backend, API keys, advertising, tracking or paid AI. Personal setup and progress are saved locally in the browser only.

## Publish on GitHub Pages
1. Create a **public** repository called `family-treasure-hunt` under the intended GitHub account.
2. Upload the contents of this ZIP directly to the repository root (not inside another folder).
3. In Settings → Pages, select Deploy from a branch → main → / (root), then Save.
4. Open the address displayed in GitHub Pages. The connected account identified during development was REDELEPHANTPROMO; the proposed address is https://redelephantpromo.github.io/family-treasure-hunt/.
5. On that website select QR cards. Confirm the permanent URL and generate 32 cards (two A4 sheets of 16). Print, or save as PDF from the print dialog. **Do not print until the permanent URL is confirmed and working.** No final URL-specific cards are included in the ZIP.

## Christmas Day
Print and cut the cards first. Start a hunt; default is Dad, Mum, Son and Daughter, 3 cards each, mixed puzzles, 60 minutes. Edit the names/rooms/settings as needed. Each player privately hides their assigned cards and registers a location. The phone passes to the next player after their turn. Once all cards are hidden, start the hunt and cooperate. The hider sits out their own search. Scan the right card or enter its printed three-digit security code, solve each puzzle, then arrange the collected digits by slot to unlock the mystery. The timer counts real elapsed time and continues into overtime; it never ends the game automatically. Use a hint if stuck. Reveal the answer to see it and continue the hunt; revealing costs one point but does not block progress. Provide a real shared reward if desired.

## Camera and privacy
Native in-game QR scanning uses BarcodeDetector where supported. On browsers without this feature, use the phone's system camera, opening the link in the very same browser that holds the hunt, or type the three-digit security code into the game. The URL hash contains only the card number. A different browser, device or private session will not have the same hunt. The separate printed security code works as a fallback. Reprint the pack if you previously printed cards without these codes. Keep the browser's site data until the hunt ends. Privacy is by taking turns and not looking; browser developer tools can reveal local game data, so this is not a cheat-proof or encrypted game. Duplicate hiding places are rejected. Custom automatic clues use a plain template if the location is unknown; a custom written riddle is preferable for unusual places.

## Safety and replay
Avoid unsafe hiding spots: no climbing, hot appliances, electrical equipment, private belongings or locked rooms. Walk on stairs. Use the same cards next year, with different locations and a shuffled route. Themes, difficulty and rooms are configurable. Up to 32 cards, 2–10 players, 1–5 per player. Version 1.1 includes 711 unique question prompts (handwritten trivia, riddles and deterministic puzzle variants), including 161 Christmas questions. A Christmas hunt uses approximately one third festive questions. Mixed balances easy, medium and hard; specific difficulty modes keep to that level. Recent questions are remembered locally where possible to reduce repeats. No paid AI is used.

## Local test
Serve the extracted folder with `python3 -m http.server 8000` and open http://localhost:8000. QR in-game camera needs a secure context (HTTPS or localhost); permanent QR printing requires https.

QR generator is bundled from Kazuhiko Arase's MIT-licensed QRCode for JavaScript (Node adaptation from qrcode-terminal). See THIRD-PARTY-NOTICES.txt.


## Version 1.2 – historical team competition rules (superseded by 1.4)
- Print the same twelve reusable cards. Cards 01–06 are Team 1/red; cards 07–12 are Team 2/blue. Existing QR codes work unchanged.
- Start team competition on both phones. Select different team numbers and optional team names. Agree on allowed rooms.
- Swap phones. Team 2 hides 01–06 and enters locations privately on Team 1’s phone; Team 1 hides 07–12 on Team 2’s phone. Swap phones back when finished. Do not reveal or move the opposing team’s cards.
- Both press Start together, walk safely, and follow the clues. Each route has 2 easy, 2 medium, and 2 hard questions, including 2 Christmas questions. The question and hiding-place difficulty is not identical but the scoring mix is equivalent.
- Cards found +10, correct answers easy +10 / medium +20 / hard +30, location or question hint −5, reveal answer −10 (and no points for that question). Wrong answer attempts cost nothing. Maximum score 180. Highest score wins; elapsed time breaks ties. Enter the other team’s result manually on either phone to compare.
- Scores and progress stay on each device. There is no live leaderboard, shared storage, anti-cheat system or automatic synchronisation. Cooperative mode still works on one shared phone or two independent phones.

## Version 1.3 – extra rooms
New room options: Utility room, Boiler room (outside the door only), Snug and En-suite bathroom. Hall replaces Hallway and Main bathroom replaces Bathroom. The original bedrooms, study and other rooms remain; names are deduplicated case-insensitively. Existing saved room lists receive the additions when starting a new game; active hunts are not altered. The updated room list applies to both cooperative and team competition.

## Version 1.4 – random reusable cards and saved scores
- Print the same 32 neutral cards on two A4 sheets. QR links for existing card numbers remain valid; reprint for the full pack and three-digit manual codes. Codes are casual anti-guessing aids, not secure authentication.
- Cooperative mode draws a unique random set. The private pass screen lists the selected cards in numeric order for easy collection.
- Competition: Team 1 generates a shared four-digit draw code, Team 2 enters the same code and selects Team 2. The phones assign distinct sets of six cards and different questions of equal difficulty mix. Teams exchange phones, hide the other team's assigned cards, exchange back, and start together. No network synchronisation or accounts.
- Both modes score +2 per found card and +2 per correct question; each location/puzzle hint, incorrect non-empty answer/card code and skip costs one point. A skipped question earns no answer points. Max six-card score 24. Highest score wins, elapsed time breaks ties.
- Local scoreboard keeps up to 100 completed results across games on the same browser. Enter the opposing team's name, score and time to save their result too. Compare same-length games. Clearing browser data removes history.
- Expanded place-specific riddle bank, selected randomly with recent clue history to avoid repeats. Custom locations still support direct clues and user-written riddles.

## Version 1.5 – install on your phone and choose a timer
Open the Pages website in Chrome on Android and select Install Game on this phone. If the browser does not offer a native prompt, use its menu → Install app or Add to Home screen. On iPhone use Safari → Share → Add to Home Screen. The green and gold Christmas-present icon appears with the short name Sharpe Hunt. No app-store download or login is needed. The installable app stays at the same URL and uses the same browser storage; do not clear site data when changing an old shortcut. The service worker attempts to cache the game for offline use after its first online load, and fetches updates online.
Both game modes now accept any whole number of minutes from 0 to 1440. Use 0 to play without a countdown. The timer continues into overtime without ending the hunt or changing the scoring. Competition teams should agree to the same limit on both phones.


## Version 1.6 – multiple teams, grab any QR card and optional prize
- Keep the existing 32 printed QR cards and security codes; no reprint is needed.
- Default setup: take any unused physical cards, register each via its QR code or printed number/security code, and save its hiding place. Numbered setup remains an option. In the hunt, the scan identifies the card, not a fixed question. The route is shuffled.
- Use 2, 3 or 4 teams with one phone per team. Choose the number of cards per team within the physical pack limit (16, 10 or 8 respectively). Share the new seven-digit game code, which encodes the settings and a common question draw. Select a different team on each phone; agree on the timer and rooms.
- Pass each phone to the next team: Team 1’s phone to Team 2, Team 2’s to Team 3, and so on, with the last team's phone going to Team 1. Hiders each take their cards from a single physical pile. Return phones to their owners before starting.
- Questions are different across teams using the same new game code and equal difficulty mix. Each team’s hiding locations and scores stay on its own phone. The same location may be used by another team without a warning; don't move other cards. Within one hiding turn, duplicate locations and registered card IDs are rejected.
- Optional prize: select a card as the final destination while hiding, or the last registered card becomes the final destination. Place the prize there. All earlier checkpoints are shuffled and the final evidence lock remains.
- Enter other teams’ scores and times to finish the leaderboard. Results and team names persist locally; choose next round to keep totals, or a new game to keep names without totals. No live sync: each phone must enter the same game code and manually enter scores. Existing cooperative mode, timer, penalties and score history remain.


## Version 1.7 – saved shared codes and competition difficulty
- Competitive games offer Mixed (default), Easy and Hard. New eight-digit codes encode this choice as well as the existing game settings. Existing seven-digit codes remain valid and use Mixed.
- Save generated or entered codes, select them from Saved codes, and copy or share them on any team phone. Continuing to private setup also saves the code. The current code stays visible during play and survives reloads; generating a new code does not remove saved codes.
- Codes are stored locally on each phone and share settings, not results or hiding locations. Continue using the same link and enter other teams' scores manually.

## Version 1.8 – invitations, live scores and rounds
- Create a game or join an existing game. The organiser edits all team names and settings, then shares one invitation link via the phone's share sheet. A full copyable invitation code is also available. Links contain the settings, names, timer, round and competition ID; no database or account is required.
- Join by opening the shared link, pasting the link or full invitation code, or selecting a saved invitation. Each phone chooses a different team. Availability is not checked online. Older 7-/8-digit codes still work but require names, timer and rooms to be agreed manually.
- The live score, completed cards and timer remain at the top during play. Enter other teams' scores and completion times at the end. The competition scoreboard shows scores and winners by round and running totals. The organiser creates and shares a fresh invitation for each next round; other teams join it. New competitions keep previous history; resetting the current competition deletes its local results after confirmation.
- All progress and scores remain local to each phone. Printed cards, QR format and the scoring rules are unchanged.


## Version 2.4 — online Family Games
New team hunts and competitive quizzes create a shared Supabase game. Share the online invitation link or 12-character code, select a unique team, mark ready, and let the host start. Scores refresh automatically (polling every three seconds while the page is open); the host can advance completed rounds or reset all online scores and preserve the team names. Keep the original browser profile to retain the host/team capability; older offline invitations and cooperative games remain local. The timer is per question on each phone, not a centrally paced question broadcast. The server restricts team ownership and host actions; answer judgement remains in the original local engine, intended for trusted family play, not anti-cheat competition. Sessions expire after 30 days of inactivity. Do not share game codes outside your group.

## Version 2.5 — player profiles and self-service waiting rooms
Every participant can create a reusable profile with a name, emoji avatar or uploaded photo. Share the room link or code; guests select their own name/profile and join. The quizmaster can join as a player or host without playing. The host locks the roster after at least two players join, then everyone prepares/marks ready and the host starts. The chosen maximum is just the waiting-room capacity. The QR hunt keeps its existing private hiding phase. New completed rounds are stored with personal history, scores and final places, and members of an online room can compare lifetime totals. The live competition scoreboard reset does not erase personal records. Logged-in local cooperative results are queued for sync when online. Existing offline invitations remain supported; previous unlinked scores remain on the original device. Profiles use a private, randomly generated recovery code (keep it secret); no email account required. A profile can be recovered on another device. The room is invite-only and roster locking prevents late joins during play. Photos are scaled to 96×96 pixels before upload. Direct database access remains blocked to clients. Server controls room and profile ownership; the existing client-side judgement is intended for trusted family play.

## Version 2.6 — Home navigation and solo quiz
The top-left logo and Home link open the main Family Games menu. An existing hunt is preserved and can be resumed from there instead of being deleted. Solo quiz uses the saved profile name by default and plays locally without creating an online room. The usual question settings, countdown, scoring and review apply; finished scores are saved locally and synced to the signed-in profile when online.

### v2.7 — Fastest Finger First
The fourth home-menu game is an online 2–4 player speed quiz with a spectator or playing host, existing player profiles and personal history. Choose Fastest Answer or Buzz In First, 2–20 questions, difficulty and 5–60 second question timers. Correct answers score 4/3/2/1 in server-received order; wrong answers −1 and unanswered 0. The buzzer gives one player up to five seconds; wrong answers or expiry release it. Supabase owns the question deck, deadline, buzzer lock and scores. A countdown hides the question until it opens; the shared network can still affect close races. Completed rounds are saved to profile history.

### v2.8 — shared question memory and quiz arcade
There are 880 distinct pub quiz questions (413 multiple-choice), with 97 new unique trivia questions in the question catalog. Solo/cooperative play remembers each displayed question locally and syncs with the saved player profile in Supabase. A selected category/difficulty pool is reshuffled only after exhausting its unseen questions. In shared rooms the host prioritises questions unseen by all members, then least-seen questions; players with different play histories may still encounter a previous question. Historic rounds before the upgrade did not store question-level history, so those cannot be reconstructed, apart from the current resumable quiz. QR hunt allocation remains unchanged.
The three additional online games reuse the host/roster, profiles, question bank and personal history: Quiz Gamble (100 starting points, virtual stakes); Last Player Standing (three lives, wrong or unanswered costs a life); Quiz Bingo (individual 3×3 numbered card, correct answers mark squares, line or full-house target, 10-point bonus). Game rules, timing, answers and points are server-controlled. They remain on the same free project; no monetary wagers or prizes are involved.

### v2.9 — victory presentation
The masthead now reflects the active game (including shared-room mode). Completed competitions announce the current round winner or joint winners on all participating devices, using the server's final points and elapsed-time tie-break; unfinished rounds do not announce a winner. Solo/cooperative completion has its own gold trophy. A short original synthesized victory fanfare plays once per round per device after a user gesture has unlocked browser sound, with a replay button on the result. Reduced-motion preferences are respected.

### v3.0 — question history and controlled trivia selection
The quiz catalog now contains 1,002 active distinct questions, including 536 multiple-choice questions. Added 138 trivia entries and retired identified duplicate facts from new decks without invalidating old invitations. Signed-in profiles share question history across devices and game modes; guests retain history on their device. Category, difficulty and answer-format pools recycle independently only on exhaustion, without deleting shared history. Mixed targets 40% general knowledge and rotates other topics, subjects and difficulty, with no more than one maths question per typical 12-question round when feasible. Unseen questions take precedence over weighting and adjacency when the eligible fresh pool is constrained. Shared games prefer questions unseen by every player, then those seen by the fewest. Old games that did not record question IDs cannot be reconstructed. QR hunt allocation is unchanged.
Regression tests: run all test-*.cjs files with Node; the rollback-only SQL regression is in supabase/tests/weighted_question_history.sql after applying the migration.

## v3.1 — offline Solo and Local Multiplayer
Open the game once with internet access and wait for the footer to say “Solo & local multiplayer ready offline”. Close all game tabs and reopen if a previous version is still installed. Solo quiz, cooperative (shared-device) pub quiz and cooperative QR hunt can then run offline, including questions, timers, saved progress, scoring, trophy and the locally synthesised fanfare. The speed/arcade games and separate-device competitions still require internet; no local network server is included. Browser storage must be enabled and may be cleared/evicted by the browser, so offline availability is not permanent.
 
Guests retain question history and scores on this device. An existing signed-in profile queues local question events and completed scores, retries after connectivity returns or when the app is reopened, and merges downloaded history without replacing local records. Keep your profile recovery code private; profile creation/recovery and cloud leaderboards need internet. If you play on a different device while offline, neither device knows the other device's newest history until it synchronises, so cross-device repeats during that gap remain possible. No database migration or new paid service is required.

Testing: run `node tests/offline-regression.cjs` from the repository root for simulated service worker/cache, question selection and retry/merge tests. Run `python tests/offline-browser.py` with Playwright and an installed Chromium browser (optionally set CHROMIUM to its executable path) for the full browser workflow with a mocked cloud API. The optional `tests/offline-supabase-rollback.sql` exercises the deployed database functions inside a transaction that is rolled back. Before release, verify real airplane-mode reload, two rounds without repeats, saved progress and trophy/fanfare, then reconnect and confirm profile history, and play one live round on two phones.
