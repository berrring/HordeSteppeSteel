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
- Verified the source and place are in the same unpushed worktree branch.
- No Roblox Studio instances were connected during this pass. The place could not be reopened, played, profiled, or recaptured here.

## Remaining verification limits

- Reopen this exact file in Studio and complete a fresh campaign from start through victory and defeat.
- Repeat the full regression suite against this exact saved Alpha place, including server authority and Fast/Instant behavior.
- Capture new screenshots and a short gameplay clip from this exact Alpha file.
- Run an equivalent standalone-client performance test and verify mesh/audio access from the reviewer account.
- Four independent classmate sessions, physical-device tests, and instructor access confirmation require human participants and accounts.
- This project uses session-only checkpoint saves. Persistent DataStore saves were cut for this candidate.
- The Alpha audio configuration intentionally has no background track. The Music controls are disabled in the Alpha menu. Verify the remaining effect asset references in Studio Output before release.

## Release status

**Prepared for review, not release-verified.** The saved file and embedded source are present and synchronized. A clean Studio reopen and fresh final regression pass were blocked because the Roblox Studio MCP server exposed no connected instances during finalization. No GitHub push was performed.
