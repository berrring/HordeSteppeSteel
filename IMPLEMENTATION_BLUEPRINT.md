# Horde: Steppe & Steel technical blueprint

Roblox Studio is the active engine. The Godot version is historical and available in `legacy/godot-reference/` and Git tag `v0.2.0-baseline`. Historical test totals belong to their original engines and revisions. See the [submission index](SUBMISSION_INDEX.md) for the named Studio suites and ten-step checkpoint checklists.

| Owner to confirm | Production scripts |
| --- | --- |
| Aziret | `GameManager.server.luau` handles campaign identity, command sequencing and snapshots. `Match.luau` owns the turn loop. |
| Ayaz | `Economy.luau`, `Campaign.client.luau` and `UISkin.luau` cover eligibility, resources and UI. The server spends resources. |
| Iskender | `Combat.luau` calculates damage and retreat, `Match.luau` commits the result, and `AI.luau` decides Rus actions. |
| Alen | `Board.luau`, `Renderer.luau`, `CampaignArt.luau` and `CameraController.luau` cover board, palette, assets and navigation. |

Checkpoint 1 preserves the authored 12-province network under `Roblox/checkpoint1/src`. The 12×12 board in `Roblox/src` is the default Checkpoint 2 setup. Both have a Mongol player, Rus AI and authoritative campaign rules. Checkpoint 2 adds terrain costs, combat reports, retreat, recruitment, construction and resource-constrained AI. The optional Frontier Skirmish place enables five player factions through the place's `HordeShared.FrontierSkirmish` attribute. It shares the Checkpoint 2 rules and has distinct faction rosters, accents and starting settlements.

The submitted [Horde 2.0 Alpha](Roblox/Horde-2.0-Alpha.rbxlx) uses production source in [Roblox/checkpoint3/src](Roblox/checkpoint3/src). The academic CP3 place has a separate frozen revision. Board plans group orders and server Match resolves eligible orders. The client interprets snapshots and CombatCue events. CampaignAudio mixes those cues locally. Renderer uses imported MeshParts. Client Scenery manages small decorations.

See the [CP3 data-flow diagram](Roblox/PROCESS.md#architecture-sketch), [frozen candidate](Roblox/checkpoint3/PLAYTEST_CANDIDATE.md) and [team and reviewer forms](Roblox/HUMAN_EVIDENCE_FORMS.md). See the [Alpha function map](Roblox/checkpoint3/CHANGELOG.md#implementation-map) for the current code paths.
