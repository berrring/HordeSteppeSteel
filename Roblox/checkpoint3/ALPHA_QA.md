# Horde 2.0 Alpha — integration QA

## Build identity

- Place: [Horde-2.0-Alpha.rbxlx](../Horde-2.0-Alpha.rbxlx)
- SHA-256: `EE35EC7CA2BBB00E4C045F81C00609367D2A7B2E1E47ED6EBD8F9C5132CB650B`
- Source: [checkpoint3/src](src)
- Embedded source check: all 19 Luau scripts in the place match the repository source at packaging time.
- Scope: integration candidate for Combat Experience 2.0, Economy & City Development 2.0, World & Army Visuals 2.0, and UI & Gameplay Experience 2.0. The academic Checkpoint 1–3 place files are retained separately.

## Verified in the earlier Studio QA session

These results were collected in Roblox Studio before the current session. They are carried forward as prior evidence, not represented as a new run during this finalization pass.

| Area | Result recorded |
| --- | --- |
| Server authority and economy | 19 focused client/server assertions passed: opening treasury, stale match rejection, enemy construction rejection, unavailable trade rejection, unchanged resources on rejected orders, canonical server costs, session save/restore, and restart cleanup. |
| Economy and AI | Economy smoke assertions passed for population gates, development tiers, production, market costs, trade quota, Silk Road activation/loss, and AI development, construction, and timber exchange. |
| Campaign outcomes | Automated Mongol campaign reached victory on turn 11. Passive campaign reached defeat on turn 5. Outcome screenshots are in the evidence folder. |
| Army and combat | Group movement planner matched server results; malformed, duplicate, enemy, occupied, and spent-unit orders were rejected. Combat outcomes were exercised across five classes and Normal, Fast, and Instant animation settings. |
| UI and mobile layout | Desktop flows for menu, construction, recruitment, save/restore, and 12×12, 14×14, 16×16 setup were recorded. iPhone 17 Pro landscape simulation showed the campaign layout; physical device interaction was not run. |
| Performance | Existing [performance report](PERFORMANCE.md) records a Studio foreground ceiling near 60 FPS across the three map sizes and discloses the background Studio pacing limitation. Standalone client performance and clean-process memory comparison remain unverified. |

See [manual QA and evidence](MANUAL_TESTING.md), [performance measurements](PERFORMANCE.md), and the screenshots and clips under [evidence](evidence/).

## Finalization checks in this session

- Copied the existing standalone Alpha place into the repository at `Roblox/Horde-2.0-Alpha.rbxlx`.
- Removed the temporary `AlphaEvidence` BindableFunction from the saved place.
- Parsed the `.rbxlx` as XML after cleanup.
- Compared each of the 19 embedded Luau sources against `checkpoint3/src`; all matched.
- Verified the source and place were synchronized in the `horde-2-alpha` worktree. The same commits were fast-forwarded to GitHub `main` on December 16, 2026.
- No Roblox Studio instances were connected during the December 16 finalization pass. The place was not reopened, played, profiled, or recaptured in that pass.

## Remaining verification limits

- Reopen this exact file in Studio and complete a fresh campaign from start through victory and defeat.
- Repeat the full regression suite against this exact saved Alpha place, including server authority and Fast/Instant behavior.
- Capture new screenshots and a short gameplay clip from this exact Alpha file.
- Run an equivalent standalone-client performance test and verify mesh/audio access from the reviewer account.
- Four independent classmate sessions, physical-device tests, and instructor access confirmation require human participants and accounts.
- This project uses session-only checkpoint saves. Persistent DataStore saves were cut for this candidate.
- The Alpha audio configuration intentionally has no background track. The Music controls are disabled in the Alpha menu. Verify the remaining effect asset references in Studio Output before release.

## Release status

**Published candidate, awaiting final human and live checks.** The saved file and embedded source are present and synchronized. Roblox Studio MCP has not yet reported a connected instance for the Checkpoint 4 verification. The campaign must be reopened and tested from a fresh session before calling the release candidate verified.

## Checkpoint 4 status — December 17, 2026

- GitHub `main` and the Alpha integration worktree were last published at `174631f2c3d83a86eb5dd467a10ea42224804a84` before this documentation/evidence update. The owner confirmed that the Dec 16 Alpha commits package four previously approved stages. No gameplay feature changes were made in this Checkpoint 4 pass.
- Opened the saved Alpha in Roblox Studio and started a fresh Mongol vs Rus 12×12 campaign, seed 1811. The live server accepted legal campaign orders through the existing command endpoint and returned Mongol victory at turn 14: 48 moves, 29 attacks, 12 recruits, and one build. This is an automated Studio scenario, not a human playtest or manual live demo.
- During this session, 29 economy smoke checks, 19 client/server QA checks, 19 match smoke checks (12×12, 14×14, 16×16; multiple seeds), group movement checks, and active-victory/passive-defeat scenario checks passed. The in-Studio console showed `[HORDE] Campaign server ready.` with no other output during the observed final run.
- New exact-Alpha evidence: [30-second fresh opening](evidence/cp4/Alpha-start-30s.mp4) and [30.028-second automated victory](evidence/cp4/Alpha-Mongol-victory.mp4), captured at 944×672 H.264 with audio stream, 0 capture drops, and no capture warnings. Victory clip SHA-256: `68CE844BA97955F95001DDE305CF1245F491D04BB8005EA82B41DC067D2550A5`.
- The classmate playtest sheet remains blank, so top human-reported issues and peer balance evidence are unverified. A second authorized account is unavailable, so external opening, asset permissions and instructor access are not verified. Defense rehearsal and standalone-client performance testing are also pending.
- The current Alpha has session-only checkpoints and no background music. Roblox Studio test success does not establish a public listing, a second-account opening, or physical-device performance.
