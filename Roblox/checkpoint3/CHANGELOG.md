# Horde 2.0 Alpha changelog

## Final course submission — December 17, 2026

Open [Horde-2.0-Alpha.rbxlx](../Horde-2.0-Alpha.rbxlx) in Studio and choose **Play → New campaign → Start campaign**. The Mongol campaign faces Rus on a 12×12, 14×14 or 16×16 board. The original CP1, CP2 and CP3 places are archived separately.

- **City development and production.** Villages grow into towns and cities once they meet population, building and treasury requirements. Farms accelerate population growth. Home terrain and owned neighboring hexes influence income. Construction and development share one slot per settlement per turn.
- **Market and Silk Road.** The Market unlocks at Town level. A faction can buy or sell food or timber once per turn. A Market at Silk Road Ford and another owned Market activate a 3-gold turn bonus. The Rus AI spends resources on development and construction and can exchange gold for timber.
- **Combat and movement.** The player previews a target before committing an attack. Attack cues drive the encounter camera, strike effects and sound. The Rus phase shows up to four attack cues on distinct tiles. The player can use Normal, Fast or Instant animation. Group orders respect separate army budgets and legal destinations. Attacks use the active army.
- **World and art.** Terrain, armies and settlements use the Studio-imported Blender kit. Town and City tier changes appear on the map. Completed buildings occupy their own plots. Ownership and action overlays reuse a flat hex template, and the client limits decorative scenery based on the view. Frontend dioramas frame the imported meshes for the title and campaign screens.
- **Interface and audio.** The field guide walks through selection, movement, building and ending a turn. The settlement shelf separates Develop and Market, exposes disabled-action reasons and previews income. Effects include bow, construction, development and trade cues. The Music control is disabled because this build has no background track.
- **Checkpoint saves and packaging.** Save and restore work during the current Studio Play session. The Alpha place contains 19 synchronized Luau scripts and ships without the temporary QA instrumentation.

The [player and build guide](README.md) gives the development thresholds, exchange costs, controls and asset preparation steps. The [QA record](ALPHA_QA.md) documents an exact-build Mongol victory on turn 14.

## Implementation map

| Module | Changes delivered in Alpha |
| --- | --- |
| Shared `Config` and `Board` | Define terrain production, development tiers, trade offers and the Silk Road site. Initialize settlement population and level when creating the board. |
| Shared `Economy` | `level` and `population` resolve settlement defaults. `terrainProduction`, `silkRoad`, `cityIncome`, `specializations` and `growth` calculate the economy. `canDevelop`, `canTrade` and `eligible` validate orders and report requirements. |
| Server `GameManager`, `Match` and `AI` | Dispatch and validate `develop` and `trade` with `Match.develop` and `Match.trade`. Apply production and population growth on the turn boundary. The AI uses the same economy checks. GameManager sends presentation cues after accepting attacks. |
| Server `Renderer` | `reset` assembles the board from templates. `ownerOverlay` marks control. `drawCity` and `addBuilding` present development and construction. `animate` and `update` handle army and combat changes. |
| Client `Campaign`, `AtlasUI` and `CameraController` | `cityPanel` and `buildingBenefit` describe city orders. `Atlas.status`, `Atlas.guide` and the action shelf present state and tutorial steps. `combatStroke` displays strikes. `Camera.encounter`, `focus` and `pause` coordinate the attack camera with normal map controls. |
| Client `Scenery`, `FeatureScenes`, `FeatureStage`, `FrontEndUI` and `CampaignAudio` | Budget and pool decorations, compose frontend dioramas through `FeatureStage.mount`, expose available audio controls and play local effects for campaign actions. |
| Packaging tools | `pack_checkpoint3.py` combines the imported donor and Luau. `PrepareWorldVisuals.luau` builds reusable templates in Studio Edit. `compose_visuals.py` regenerates the Blender stage compositions. |

[Current Alpha source](src) · [Final submission](../../SUBMISSION_INDEX.md)
