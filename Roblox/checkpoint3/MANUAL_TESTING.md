# Checkpoint 3 verification

Roblox Studio 0.749. Local Play sessions. This is development verification, with the classmate review tracked in the [playtest form](PLAYTEST.md).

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

## Army and combat presentation

Reopened the rebuilt place in Studio, started a 12×12 campaign on seed 1811, and moved the Horse Archer toward Sarkel. On turn 2, the preview predicted 5 damage and 15 HP remaining for a Rus Spearman. Confirming the attack produced the displayed result. During the next Rus turn the camera followed the melee strike that routed the Horse Archer. The server snapshot and removal of the board model agreed. The client console showed zero errors in that sequence.

The 19 smoke checks and 17 focused rule checks passed. The rules scenarios still produced a Mongol win on turn 11 and a Rus win against an idle player on turn 5. Retreat calculation passed the focused tests. Its presentation was not captured in this run.

The opening viewport was 502×521 with automatic quality. A five-second sample on the pre-change build measured 12.00 FPS and 84.45 ms p95. The rebuilt place measured 17.14 FPS and 59.32 ms p95. Scene Analysis reported 319 and 315 3D objects respectively. Studio pacing varied between runs, so these timings do not establish a performance gain or prove that combat sustains 30 FPS. Standalone and physical-device combat performance remain unverified.

[Army selection](evidence/combat/army-selection.jpg) · [Reach and targets](evidence/combat/attack-range.jpg) · [Attack preview](evidence/combat/attack-preview.jpg) · [Arrow release](evidence/combat/arrow-release.jpg) · [Turn 5 defeat](evidence/combat/campaign-defeat.jpg) · [7-second combat clip](evidence/combat/combat-sequence.mp4)

## Gameplay pacing

On the reopened Studio build, **Select all** selected the three starting armies. One board click moved two armies to distinct tiles and left the third in place. The group check also exercised a destination that moved all three armies, matched the shared planner to server results, and rejected malformed lists, duplicate and enemy IDs, occupied destinations, and spent armies. The pause control cycled through Normal, Fast, and Instant. An Instant group move placed all three models at their committed destinations. Ending the turn advanced the tutorial and highlighted the next available army without following individual Rus actions.

Both Studio replays used 12×12 seed 1811 and the same scripted commands with [PlaytestDriver](PlaytestDriver.luau). They won on turn 11 with 41 moves, 26 attacks, 10 recruits, 2 builds, and 10 End Turn commands. Time through victory includes the same 110 ms pause requested between commands. Command latency measures accepted request to server reply and excludes that pause.

| Measure | Before | After |
| --- | ---: | ---: |
| Campaign replay | 64.0 s | 36.5 s |
| End Turn mean | 2.40 s | 0.18 s |
| Attack mean | 0.79 s | 0.18 s |
| Move mean | 0.046 s | 0.176 s |
| Recruit mean | 0.044 s | 0.176 s |
| Build mean | 0.044 s | 0.176 s |

The two updated runs took 36.6 s and 36.5 s. Short orders regressed in these Studio samples, with their times clustered around 176 ms. The captures do not isolate frame pacing from command overhead or predict standalone latency. Group orders were tested separately, so the replay comparison excludes time saved from replacing individual clicks.

The 19 smoke checks and 17 focused rules checks passed. The reference victory and defeat still occurred on turns 11 and 5. [Group movement screenshot](evidence/pacing/group-movement.jpg) · [7-second gameplay recording](evidence/pacing/group-and-turn.mp4)

## Settlement development

Reopened the standalone build in Studio and used the campaign UI on 12×12 seed 1811. Built Sarai's farm, timber camp, and fortress over three turns. The selected plot preview matched the completed mesh. The landmark persisted as each upgrade was added. The finished card reported 6 gold, 8 food, and 7 timber per turn from Sarai, plus 4 total defense and three completed buildings. The empire food increase from the farm and the timber increase from the camp were each 4 per turn.

Recruited one Horse Archer and observed its teal rally message. A single group order captured four neutral tiles. The holdings counter went from 7 to 11 and the feed reported the four holdings and the resulting +1 food per turn. Close-up screenshots use a temporary Studio camera pose. The gameplay camera uses its existing controls.

All 36 existing rules checks and the group movement smoke check passed. The scenario replays still reached Mongol victory on turn 11 and passive defeat on turn 5. The renderer adds one MeshPart per completed plot, reuses the original imported assets, and retains the settlement model between upgrades. This pass did not include a physical-device or frame-rate benchmark.

[Sarai at the start](evidence/settlements/sarai-opening.jpg) · [Farm preview](evidence/settlements/farm-preview.jpg) · [Farm income](evidence/settlements/farm-complete.jpg) · [Recruitment](evidence/settlements/recruit-rally.jpg) · [Developed Sarai](evidence/settlements/sarai-developed.jpg) · [Sarai districts](evidence/settlements/sarai-districts.jpg) · [Novgorod timber quarter](evidence/settlements/novgorod-timber-quarter.jpg) · [Territorial expansion](evidence/settlements/territory-expansion.jpg)

## Audio and atmosphere

In the saved audio revision, both background tracks loaded and produced nonzero playback loudness in Studio. The title and pause menus both opened the mixer. Muting Music left Effects at 78% after adjustment. Muting Effects left the restored Music level at 42%. Effects were then restored to 68% for recording.

A live command replay fired bow and impact sounds. The victory dialog played the ascending cue. Restarting and ending turns until the Rus captured Sarai played the descending cue on the defeat dialog.

The live clip shows farm construction, Horse Archer recruitment, and End Turn. Studio's capture contains 48 kHz stereo AAC. A decoded volume scan measured a peak of −17 dBFS in the six-second clip. The client uses five reusable sound objects, and the 36 rules checks, campaign scenarios, and group movement check passed.

[Recorded Studio gameplay with live sound](evidence/audio/settlement-audio.mp4) · [Audio sources and settings](AUDIO.md)

## CP3-RC1 audit rerun

The saved place matched the [frozen candidate](PLAYTEST_CANDIDATE.md) by SHA-256 and all 19 embedded production sources. The December 7 Studio audit returned 19 smoke checks, Mongol victory on turn 11, Rus victory on turn 5 and a group order that moved three armies. A live 12×12 seed 1811 campaign showed the first-turn tutorial and advanced from step 1/4 to 2/4 with Next Army. The title music loaded on the local account. The [team review form](../HUMAN_EVIDENCE_FORMS.md) records the completion sign-off.
