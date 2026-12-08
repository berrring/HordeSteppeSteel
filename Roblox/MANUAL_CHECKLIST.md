# Checkpoint 2 — Studio verification

Open the [pinned Checkpoint2.rbxl](CP2_HAND_IN.md) in Roblox Studio and press **Play**. Choose **New campaign → 12 × 12 → seed 1811 → Start campaign**. This checklist is specific to CP2.

## Ten-step run — December 7, 2026

Studio `0.749.0.7491426`, development computer, exact copy of the pinned build. Methods indicate whether the evidence was observed in the live client, issued through its normal command endpoint, checked in the Studio server rules, or read from an earlier recording. Peer interpretation and another-computer access have independent sign-offs.

| ID | Steps and expected result | Actual result and evidence | Verdict |
| --- | --- | --- | --- |
| CP2-01 | Start the seeded 12×12 campaign. Expect Turn 1, 144 tiles and six armies. | Menu clicked in Studio. Live snapshot recorded seed 1811, 144 tiles, three Mongol and three Rus armies. HUD showed the Mongol faction and Turn 1. | PASS |
| CP2-02 | Identify the ford and bridge. Check that water blocks movement and the two crossings are available where path costs permit. | Live board snapshot counted one Ford, one Bridge and nine Water tiles. [MatchSmoke](tests/MatchSmoke.luau) rejected water traversal. The live HUD identified FORD / BRIDGE. | PASS |
| CP2-03 | Select an army. Move once to a reachable tile and check placement and spent movement. | Click selected Infantry in the inspector. With the live command endpoint Light Cavalry U2 reached tile `0:2` with 0 movement. Studio smoke confirmed path cost, occupancy and blocked moves. | PASS |
| CP2-04 | Build a farm in Sarai and attempt the same build again. Expect a single charge and an intelligible rejection. | Normal client endpoint recorded `34/27/22 → 31/27/15` gold/food/wood. The repeat returned “Already built.” and the purse stayed `31/27/15`. The December 3 UI run recorded the same disabled reason. | PASS |
| CP2-05 | Recruit a Horse Archer. Check cost and once-per-turn eligibility. | Live client endpoint recorded seven armies and a purse of `21/20/15`. Server smoke rejected the second recruit in a turn. | PASS |
| CP2-06 | Resolve combat and test a mounted counter, low-health retreat and blocked escape. | In the Studio server, [focused checks 1–8](tests/Checkpoint2.luau) passed. A spear gained +4 against a mounted unit, a defender retreated once, and blocked escape was reported. Smoke checked out-of-range and repeat attack rejection. | PASS |
| CP2-07 | End Turn. Check Rus actions, player income and control returning. | Normal client endpoint returned Mongol Turn 2 after seven Rus actions. The reported and observed income was +6 gold, +10 food and +3 wood. | PASS |
| CP2-08 | Check that Rus pays for reinforcement and uses legal actions. | Focused checks 12–16 passed in Studio. These cover exact Rus recruit and fortification costs, no free AI order with empty resources, rejection of a distant attack and paid reinforcement at the threatened border. | PASS |
| CP2-09 | Advance the Mongol campaign to Novgorod and verify victory. | [Studio scenario](tests/CampaignScenarios.luau) resolved Mongol victory on turn 12. Earlier [recorded final battle and result](evidence/checkpoint2/victory-03.mp4) show the victory screen on turn 12. | PASS |
| CP2-10 | Advance an idle Mongol campaign until the Rus take Sarai. | Studio scenario and focused checks resolved Rus victory on turn 5. Earlier [defeat recording](evidence/checkpoint2/defeat-01.mp4) shows the defeat screen on turn 5. | PASS |

The fresh run returned 19 smoke and 17 focused checks. Direct endpoint observations exercised the same server commands as the game controls. The fresh run used server scenarios for the ending cases, with retained live recordings for presentation. Use the [human form](HUMAN_EVIDENCE_FORMS.md) for fairness, readability and external access.

## December 3 baseline evidence

| Scope | December 3 Studio evidence |
| --- | --- |
| Build and 12×12 setup | Actual menu launched a 144-tile board with six starting armies. Portable units, settlements and crossings were visible in the client. |
| Smoke rules | 19 groups passed, covering nine seeded sizes/maps, movement, resource costs, occupancy, both outcomes and repeated AI turns. |
| Focused combat/economy | 17 groups passed, covering range, unit types, damage, retreat, blocked escape, the mounted counter, once-only occupancy, paid AI purchases and border fortification. |
| Recruitment and build UI | Recruited Horse Archer and built Farm through the city panel. Farm displayed “Already built.” The server rejected a repeat charge. Precise missing-resource feedback was verified in the shared rules suite. |
| Turn commands | The live server blocked an overlapping End Turn during the Rus phase and rejected a stale turn after returning control. |
| Defeat recording | Seed 1811, idle Mongol turns, Rus captured Sarai on turn 5. The client displayed the defeat screen. |
| Victory recordings | Seed 1811, reference controller issued the regular player commands and the UI ended player turns. Mongols captured Novgorod on turn 12 and the client displayed victory. Recorded in three consecutive clips due to Studio's recording limit. |

- [Defeat](evidence/checkpoint2/defeat-01.mp4)
- Victory [part 1](evidence/checkpoint2/victory-01.mp4), [part 2](evidence/checkpoint2/victory-02.mp4), [part 3](evidence/checkpoint2/victory-03.mp4)

Human verification pending. Ask a teammate who did not build the feature to try a battle, a blocked purchase, the crossings and the AI turn. Record tester, build commit, expected behavior, actual behavior and any surprising AI decision. Subjective difficulty and fairness require this playtest.
