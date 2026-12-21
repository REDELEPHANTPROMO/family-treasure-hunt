# Development verification
- JavaScript syntax checked with Node.
- Simulated DOM interaction test passed: private four-player setup, custom riddle, 12 unique shuffled checkpoints and puzzles, wrong-card rejection, clue hint, answer checking, final evidence collection and code unlocking.
- QR generation tested with an example HTTPS URL (12 and 30 cards); confirmation required before generation. No final permanent QR set generated.
- Real browser visual/camera testing could not be completed: the installed Chromium launcher had no browser binary. No live hosting or personal-device tests were performed.

## Before Christmas Day
1. Open the deployed Pages site on the phone that will run the game.
2. Confirm the live URL on the QR cards screen. Generate and print one test sheet.
3. Start a small 2-player, 1-card-each game. Hide the two cards, then test the camera and number fallback. Camera links must open in the same browser as the saved game.
4. Refresh the page during the hunt and verify it returns to the same checkpoint.
5. Finish the game, then start the real four-player hunt.

## Version 1.1
Node simulation passed: 711 unique question prompts, 50 rounds of route generation at 2/12/30 checkpoints, balanced mixed difficulty, Christmas allocation, single-level non-Christmas routes, reveal answer and continue, and all original route checks. Physical phone camera testing remains required.

## Version 1.2
Node simulated both independent six-card competition routes from setup to final code. Verified distinct card ranges and rejection of opposite-team cards, 2/2/2 difficulty and 2 Christmas questions, score and hint/reveal arithmetic, result comparison, and return to the cooperative menu. Original 12-card cooperative regression also passed. Test on the actual two phones before the family event.

## Version 1.3
JavaScript syntax check and Node simulated room tests passed for 14 distinct default rooms, alias deduplication, existing saved room list migration, boiler-room outside-only choice, custom snug hiding choices and unchanged card numbering. No physical device gameplay retest.

## Version 1.4
Node simulated DOM tests passed: all 9,000 four-digit draws produce 32 unique cards; two phones with the same draw code receive disjoint six-card sets and distinct questions; 32 distinct manual security codes; all 14 rooms have at least ten location/clue combinations (197 total); cooperative and both competitive hunts from setup through final lock; correct card/answer points, incorrect attempt penalties, repeated hint/skip protection, manual result comparison and saved history after reset and reload; all 32 QR canvases generated, grouped into two 16-card print sections. Room migration regression and JavaScript syntax checks passed. Real phone camera and printer pagination still need a practical test.

## Version 1.5
Node syntax checks, simulated cooperative and two-team gameplay with custom time limits, existing room catalog regression, and manifest/icon dimensions and referenced asset checks passed. Native Android install prompt, home-screen appearance and offline browser operation require a physical device test.


## Version 1.9
- Automated Node question tests (`node test-questions.cjs`): 2,640 cases across all supported team counts, round lengths, difficulty levels and festive settings; identical difficulty/format profiles, deterministic shared-link allocations, distinct prompts, shuffled choice options, repeat avoidance and conservative answer matching.
- Simulated DOM integration (`node test-game.cjs`): two isolated phone sessions from the same invitation, question progression, wrong-choice penalties, reload persistence, final code, score entry/carry, next-round invitation offsets, cooperative typo acceptance, and two-stage location hints with one-point deductions.
- Existing QR URLs, IDs, storage keys and saved route indices remain unchanged. Old invitations are accepted; everyone should refresh before starting a new round. A legacy numeric-only code cannot carry cross-round question history between phones.
- The browser launcher has no Chromium binary in this environment; real handset/camera and offline testing remain outstanding.

## Version 2.0 — separate Family & Pub Quiz
- `node test-quiz.cjs`: deterministic same/different quiz allocation across topics, modes, difficulty and round size; valid invitations, balanced formats and distinct questions, clear rejection for undersized topic banks, repeat avoidance across rounds, independent individual-phone sessions, choice and written answer scoring, hints and skips, reload, manual result entry, cumulative round continuation and cooperative timer expiry.
- `node test-questions.cjs` and `node test-game.cjs`: existing v1.9 hunt regressions pass.
- Quiz mode has separate browser storage, shared links and offline assets; all existing QR URLs and hunt storage remain unchanged. No live central synchronisation. Real device/browser verification remains outstanding.

## Version 2.1 — festive game menu
- Three equally weighted Christmas-themed cards for cooperative hunt, team hunt and pub quiz. Responsive styling uses one card per row on phones and three equal columns on larger screens.
- Simulated home navigation confirms both existing hunt buttons and the separate quiz link. All quiz and hunt regression tests passed. Actual handset visual and camera testing remain outstanding.

## Version 2.2 — quiz scoring explanation
- Before and during each round, the scoring rules are visible; feedback shows the question points and hint deduction. After each round, the separate right/wrong/skip/hint/unanswered subtotals add to the final score; newly saved local results retain this breakdown.
- Automated tests confirm 11-point and 2-point examples, all deduction types, pending hint on expiry, total reconciliation, saved history, and all prior quiz and treasure hunt regressions. No scoring rules changed.

## Version 2.3 — question timers and score resets
- Optional host-selected 5, 10, 15, 20, 25, 30, 45 or 60-second question timers, separate from the round timer. Shared invitation includes the setting; deadline survives refresh. Time expiry scores −1, plus any hint deduction.
- Host can reset a completed quiz competition to round 1 with a fresh invitation; separate clear buttons for saved quiz and hunt scores require confirmation, affect this phone only, and preserve the other game's history.
- Tested automatic expiry, timer reload, score totals, history cleanup and fresh invitation. All previous quiz and hunt tests passed. Live multi-phone sync still requires a backend.
