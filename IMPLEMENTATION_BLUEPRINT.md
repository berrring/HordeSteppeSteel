# Horde: Steppe & Steel technical blueprint

Roblox Studio is the active engine. The Godot version is historical and available in `legacy/godot-reference/` and Git tag `v0.2.0-baseline`. The earlier 74/74 and 87/87 counts refer to separate Godot suites. Current verification uses named Studio scenarios and the ten-step checkpoint checklist.

| Owner to confirm | Production scripts |
| --- | --- |
| Aziret | `GameManager.server.luau` handles campaign identity, command sequencing and snapshots. `Match.luau` owns the turn loop. |
| Ayaz | `Economy.luau`, `Campaign.client.luau` and `UISkin.luau` cover eligibility, resources and UI. The server spends resources. |
| Iskender | `Combat.luau` calculates damage and retreat, `Match.luau` commits the result, and `AI.luau` decides Rus actions. |
| Alen | `Board.luau`, `Renderer.luau`, `CampaignArt.luau` and `CameraController.luau` cover board, palette, assets and navigation. |

Checkpoint 1 preserves the authored 12-province network under `Roblox/checkpoint1/src`. The 12×12 board in `Roblox/src` is the default Checkpoint 2 setup. Both have a Mongol player, Rus AI and authoritative campaign rules. Checkpoint 2 adds terrain costs, combat reports, retreat, recruitment, construction and resource-constrained AI. The optional Frontier Skirmish place enables five player factions through the place's `HordeShared.FrontierSkirmish` attribute. It shares the Checkpoint 2 rules and has distinct faction rosters, accents and starting settlements.

A feature counts as ready for formal submission after live Studio verification, an independent teammate playtest and a decision or AI-log entry. See [the evidence checklist](Roblox/CHECKPOINT_REVIEW.md).
