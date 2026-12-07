# Checkpoint 3 verification

Roblox Studio 0.749. Local Play sessions. This is development verification, with four independent classmate sessions pending.

| Check | Observed result |
| --- | --- |
| Saved place and 12×12 map | Opened the generated place and started a campaign. Seed 1811 had 144 tiles, 259 active MeshParts, and 26 distinct mesh IDs. |
| First-turn tutorial | Selected an army, moved it to a teal tile, and ended the turn. The guide advanced to its final step after the AI turn. |
| Construction | Previewed the farm at Sarai, confirmed, saw the completion cue, and checked the 3 gold and 7 wood deduction. |
| Recruitment | Recruited a Horse Archer, saw its spawn cue, and checked the city’s once-per-turn limit. |
| Group selection | Select All marked the four friendly armies after recruitment. The active army supplied the move range. |
| Active run | Seed 1811, automated Studio client using the normal command endpoint. Mongols captured Novgorod on turn 11 after 41 moves, 26 attacks, 10 recruits, and 2 builds. The result screen appeared when the UI refreshed. [Victory](evidence/victory.jpg) |
| Passive run | Restarted seed 1811 and clicked End Turn five times. Rus captured Sarai on turn 5 and the defeat screen appeared. [Defeat](evidence/defeat.jpg) |
| Server regressions | The preceding CP3 iteration passed 19 smoke and 17 focused rule checks. Server smoke also exercised 12×12, 14×14, 16×16, and all 30 distinct ordered civilization pairings through one AI turn. |
| Mobile | The final revision opened in iPhone 17 Pro landscape simulation at a reported 750×381 viewport. Recruit and Build tabs were visible in the compact inspector. Physical touch and full simulated interaction were not verified. [Phone layout](evidence/mobile.jpg) |
| Performance | Desktop Studio baseline, seed 1811, 758×536, Automatic quality, seven-second capture-free sample of the opening view. 11.9 average FPS and 84.9 ms p95. Below the 30 FPS target. GPU bottleneck and standalone client performance remain unverified. |

Victory and defeat evidence precede the small map-profile and inspector refinements. The final file was reopened for the simulated phone start and layout check. The four [classmate sessions](PLAYTEST.md), cross-account mesh access, physical device testing, and stable 30 FPS remain submission gates.

## Performance revision

Reran 19 smoke checks and 17 focused checks on the optimized build. A live replay on seed 1811 won on turn 11 through normal player commands. Clicking End Turn on five idle turns produced the defeat screen. On 16×16, build, recruit, save, advance, and restore returned to turn 1 with the farm and recruited army intact while preserving the original tile objects. Select All still marked the three opening armies, and hovering two destinations retained the existing move overlays. Panning changed the nearby scenery set while all 144 tiles remained present.

The focused desktop opening views for all three map sizes averaged approximately 60 FPS. This supersedes the earlier 11.9 FPS sample as the foreground Studio observation. Standalone and physical-device checks remain open. [Performance investigation](PERFORMANCE.md)

## Interface overhaul

Tested by reopening the rebuilt `Checkpoint3.rbxlx` in Studio Play. The desktop logical viewport was 502×521. The iPhone 17 Pro preset was 874×402, with Studio reporting a 750×381 gameplay viewport and a 750×323 safe interface area. The place uses the existing landscape orientation on phones. The simulator was reset afterward.

| Check | Observed result |
| --- | --- |
| Desktop command dock | Cleared the side inspector and kept End turn and the army controls at the bottom. Select all marked four friendly armies after a recruit, and Next army switched the active army. |
| Desktop hover help | Hovering Next army displayed the control's explanation and Tab shortcut. |
| Desktop build, recruit, and save | Previewed, canceled, previewed again, and confirmed the Sarai farm. Recruited a Horse Archer and advanced to turn 2. The server snapshot confirmed the farm and recruit, and the pause menu saved the current session. |
| Session restore | Restarted seed 1811 from the result screen. Saved on turn 1, advanced to turn 2, and restored turn 1 from the redesigned pause menu. |
| Campaign setup | Started 12×12, 14×14, and 16×16 from the redesigned setup and confirmed the chosen map size and numeric seed in the live server snapshot. |
| Phone simulation | Used the menu to start a campaign, recruited a Horse Archer, checked the visible once-per-turn restriction, selected and moved an army, and ended the turn. The tutorial reached step 4/4. |
| Rules regressions | Passed 19 smoke checks and 17 focused checks. In the automated reference scenarios, the active Mongols won on turn 11 and an idle campaign fell to the Rus on turn 5. |
| Result screen | Ended each turn without issuing orders in the 12×12 seed 1811 playtest. The Rus captured Sarai on turn 5, and the rebuilt result dialog opened. [Defeat screen](evidence/interface/after-defeat.jpg) |
| Console | The observed desktop and phone campaign flows reported zero client errors. |

The renderer, scenery culling, gameplay code, and mesh IDs were carried forward. The camera framing changes the opening composition to account for the dock. Independent physical-device performance and touch-gesture checks remain pending.

In the current Studio session, a five-second 12×12 timing check at Sarai averaged 17.03 FPS on the pre-interface backup and 17.14 FPS on the rebuilt place using the same seed and viewport. Both runs showed low frame pacing. This pair does not establish the independent performance ceiling of the new interface or a memory comparison between clean processes. [Earlier profiling and pacing controls](PERFORMANCE.md)

| Screen | Before | After |
| --- | --- | --- |
| Main menu | [Before](evidence/interface/before-menu.jpg) | [After](evidence/interface/after-menu.jpg) |
| Campaign setup | [Before](evidence/interface/before-setup.jpg) | [After](evidence/interface/after-setup.jpg) |
| Opening at Sarai, same 12×12 seed and viewport | [Before](evidence/interface/before-game.jpg) | [After](evidence/interface/after-game.jpg) |

[Army card](evidence/interface/after-unit.jpg) · [Construction shelf](evidence/interface/after-build.jpg) · [Build slot preview](evidence/interface/after-placement.jpg) · [Recruitment shelf](evidence/interface/after-recruit.jpg)

[Phone menu](evidence/interface/phone-menu.jpg) · [Phone setup](evidence/interface/phone-setup.jpg) · [Phone board](evidence/interface/phone-game.jpg) · [Phone recruitment restriction](evidence/interface/phone-recruit.jpg) · [Phone turn 2](evidence/interface/phone-turn.jpg)
