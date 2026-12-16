# Horde: Steppe & Steel submission index

Checkpoints 1–3 remain preserved as separate academic places. Checkpoint 4 is the release-candidate and defense rehearsal for Horde 2.0 Alpha. GitHub `main` contains Alpha at commit `174631f` (verified December 16, 2026). The Alpha is not a replacement for the frozen CP3-RC1 reference.

| Checkpoint | Open in Studio | Production source | Test results and demo |
| --- | --- | --- | --- |
| CP1 · Stable loop | [Checkpoint1.rbxl](Roblox/Checkpoint1.rbxl) | [Authored campaign](Roblox/checkpoint1/src) | [Ten-step results](Roblox/checkpoint1/docs/CHECKPOINT_1_MANUAL_TESTS.md), [server validation record](Roblox/checkpoint1/docs/Checkpoint1-Security.md), [full-turn clip](Roblox/checkpoint1/docs/evidence/Final-Build-Opening.mp4), [demo route and limits](Roblox/checkpoint1/CP1_HAND_IN.md) |
| CP2 · Combat and AI | [Checkpoint2.rbxl](Roblox/Checkpoint2.rbxl) | [Expanded rules](Roblox/src) | [Ten-step results](Roblox/MANUAL_CHECKLIST.md), [victory clips, defeat, and immutable release reference](Roblox/CP2_HAND_IN.md) |
| CP3 · Playtest and balance | [Checkpoint3.rbxlx](Roblox/Checkpoint3.rbxlx) | [Eastern Frontier campaign](Roblox/checkpoint3/src) | [Frozen candidate](Roblox/checkpoint3/PLAYTEST_CANDIDATE.md), [Studio results](Roblox/checkpoint3/MANUAL_TESTING.md), [playtest forms](Roblox/checkpoint3/PLAYTEST.md), [performance](Roblox/checkpoint3/PERFORMANCE.md) |
| CP4 · Release candidate and defense | [Horde-2.0-Alpha.rbxlx](Roblox/Horde-2.0-Alpha.rbxlx) | [Alpha campaign source](Roblox/checkpoint3/src) | [Release checklist and status](Roblox/CHECKPOINT4_RELEASE.md), [QA record](Roblox/checkpoint3/ALPHA_QA.md), [six-minute defense](Roblox/CHECKPOINT4_DEFENSE.md), [Roblox publishing copy](Roblox/PUBLISHING_COPY.md), [main branch](https://github.com/berrring/HordeSteppeSteel/tree/main) |

## Open and play

1. Open the [GitHub repository](https://github.com/berrring/HordeSteppeSteel). Select the approved submission revision, then **Code → Download ZIP** and extract it.
2. In Roblox Studio, sign in and use **File → Open from File** to open the checkpoint place. Press **Play**, choose **New campaign** and **Start campaign**. Use the default 12×12 setting for CP2 and CP3. The CP1 scenario always uses the authored 12-province board.
3. Select an army, move along a highlighted route, and press **End turn**. CP3 reviewers should use seed **1811** and check that imported meshes and audio load with their account.
4. Roblox Studio is the only editor required to play the saved places. The CP3 MeshParts and hosted audio are Roblox asset references and require Roblox availability and applicable permissions. Authoring tools are needed only to rebuild or reimport assets.

## Documentation and hand-in evidence

- [Process Document v1](Roblox/PROCESS.md) · [Technical blueprint and owners](IMPLEMENTATION_BLUEPRINT.md) · [Decision Log](DECISION_LOG.md) · [AI use and human review records](AI_TRANSPARENCY.md) · [Asset credits and permissions](Roblox/checkpoint3/ASSET_CREDITS.md).
- [Team, peer, Swap Review and external access forms](Roblox/HUMAN_EVIDENCE_FORMS.md) · [CP3 classmate playtest sheet](Roblox/checkpoint3/PLAYTEST.md).
- [Historical Godot reference](legacy/godot-reference/README.md) · [Retired Python prototype](legacy/python-prototype/README.md) · [Optional Frontier Skirmish build](Roblox/FrontierSkirmish.rbxl).
