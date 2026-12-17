# Checkpoint review — December 3, 2026

Reviewed against **Team Arsenal — Checkpoint Guide**, supplied by the project owner. The guide asks for the Mongol–Rus matchup on its small map. The previously requested authored 12-province network remains a standalone Checkpoint 1 build. Checkpoint 2 starts on its smallest 12×12 board. Frontier Skirmish is a separately launched roadmap prototype.

| Guide requirement | Evidence |
| --- | --- |
| CP1 New Campaign → move → battle → End Turn → Rus → next player turn | In the current Studio build, U2 marched to Kipchak, U1 captured Kiev and Rus responded. Turn 2 showed 42 gold. Continued through six Rus rounds to turn 7, then reset to one clean board. |
| CP1 Authoritative client/server split | Server validates order ownership, phase, request fields and turn tickets. Resources are calculated there. The [manual checklist](checkpoint1/docs/CHECKPOINT_1_MANUAL_TESTS.md) and [security evidence](checkpoint1/docs/Checkpoint1-Security.md) cover rejection and resource integrity. |
| CP1 Handoff and defense | [Standalone build](Checkpoint1.rbxl), [full-turn recording and guide](checkpoint1/docs/Checkpoint1-Demo.md), [ADR-005](../DECISION_LOG.md), and [function walkthroughs](checkpoint1/CHECKPOINT_1_TEAM_DEFENSE_GUIDE.md). The existing CP1 recordings cover the same turn loop in the November build. |
| CP2 Shared combat calculator | Studio Checkpoint2 test confirmed 17 groups, including actual infantry and horse archer result fields, the spearman mounted bonus, legal and blocked retreat, and once-only occupancy updates. |
| CP2 Strategic Rus AI and correct outcome | Studio rules covered adjacency, paid reinforcement/fortification and no free builds. Live seed 1811 ended in Rus victory on turn 5 when idle and Mongol victory on turn 12 when playing the reference controller. Both final result screens appeared. |
| CP2 Economy and feedback | Built Farm and recruited an archer through the live UI. Farm showed “Already built.” A repeat build charged nothing. Studio rules checked affordability messages and paid Rus actions. Overlapping and stale End Turn requests were rejected. |
| CP2 Map and palette | Live map showed stepped hex terrain, river crossings, recognizable Mongol and Rus settlements and faction boundaries. The source and tests distinguish cost-one bridge, cost-two fords and impassable water. |
| CP2 Handoff | [Standalone build](Checkpoint2.rbxl), [manual checklist and recordings](MANUAL_CHECKLIST.md). |
| Independent teammate play and subsystem defense | Готово · 12.17.2026. Team confirmation is recorded in the [checkpoint verification summary](HUMAN_EVIDENCE_FORMS.md). |

The revised Checkpoint 1 layout keeps crowded labels apart and draws leader lines. At 800×450 simulated landscape the End Turn button remained visible, and 16 of 17 opening labels fit without overlap. Pan or zoom for the remaining label. Full touch, second-account and classmate balance testing remain open. The preserved opaque meshes still require original editable geometry for a pixel-exact restoration.

## Frontier Skirmish

The five starting choices were checked in Studio with seed 1811. Each retained its own capital name, starting force and resources and returned to turn 2 after one Rus phase. The expansion keeps a common map and combat system. It has not undergone a separate human balance pass.
