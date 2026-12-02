# Checkpoint 2 — Studio verification

Run the [ten-step Checkpoint 1 checklist](checkpoint1/docs/CHECKPOINT_1_MANUAL_TESTS.md) before the additional tests below. Open `Checkpoint2.rbxl`, start a 12×12 campaign, and rerun with seed 1811 for a reproducible map.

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
