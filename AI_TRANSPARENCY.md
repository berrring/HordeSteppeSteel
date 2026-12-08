# AI Transparency Log — Horde: Steppe & Steel

This document records all AI-assisted engineering and design work across Team Arsenal. Every team member must log AI usage, personal reviews, manual modifications, and testing procedures for their assigned subsystem.

---

## Log Entry Template

```markdown
### Entry: [Subsystem / Feature Name]
- **Team Member:** [Aziret / Ayaz / Iskender / Alen]
- **Date:** [YYYY-MM-DD]
- **AI Tool Used:** [e.g. Antigravity / Claude / Gemini]
- **Assistance Scope:** [Architecture design / code drafting / refactoring / test writing]
- **Generated Output:** [Describe classes, methods, or documents drafted with AI]
- **Student Review & Manual Modifications:** [Explain what you verified, corrected, or rejected]
- **Testing Procedure:** [Command line, unit test, or in-engine demonstration used to verify]
```

---

## Team Entries

### Entry: Checkpoint 4 Architecture & Technical Validation
- **Team Member:** Team Arsenal (Aziret, Ayaz, Iskender, Alen)
- **Date:** 2026-11-03
- **AI Tool Used:** Antigravity (Advanced Agentic Coding)
- **Assistance Scope:** Technical audit, risk validation, file ownership matrix, combat formula reconciliation, and implementation blueprint.
- **Generated Output:** `IMPLEMENTATION_BLUEPRINT.md`, `DECISION_LOG.md`, `AI_TRANSPARENCY.md`.
- **Student Review & Manual Modifications:**
  - Verified 74/74 test baseline using Godot 4.7.2 console.
  - Corrected combat math to preserve exact `game_manager.gd` calculations without arbitrary coefficients.
  - Corrected bridge spawning coordinates to satisfy `pos1.x * pos2.x < 0` and midpoint constraints.
  - Enforced strict five-color palette across all UI states and materials.
- **Testing Procedure:** Executed `godot --headless -s scripts/tests/test_godot_gameplay.gd` (74/74 passing).

### Entry: Economy Validation Service & Themed Campaign HUD
- **Team Member:** Ayaz
- **Date:** 2026-11-04
- **AI Tool Used:** Antigravity (Advanced Agentic Coding)
- **Assistance Scope:** Implementation of stateless `EconomyManager`, dynamic HUD button state reflection, 5-color palette theme resource generation, and dedicated test suite.
- **Generated Output:** `HordeGodot/scripts/core/economy_manager.gd`, `HordeGodot/scripts/ui/campaign_hud.gd`, `HordeGodot/assets/theme/game_theme.tres`, `HordeGodot/scripts/tests/test_economy_validation.gd`.
- **Student Review & Manual Modifications:**
  - Verified building costs, incomes, and defense bonuses against authoritative source in `campaign_controller.gd`.
  - Added strict uniqueness check preventing duplicate building construction in any province.
  - Implemented dynamic HUD button updates (`update_actions_state()`) connected to province selection and resource updates.
  - Verified StyleBoxFlat overrides for normal, hover, pressed, and disabled (0.40 alpha) states matching 5-color palette.
- **Testing Procedure:** Executed `godot --headless --path HordeGodot -s scripts/tests/test_economy_validation.gd` (20/20 passing) and full regression `scripts/tests/test_godot_gameplay.gd` (86/86 passing).

### Entry: Historical Godot campaign repair

- **Team Member:** Individual owner unconfirmed.
- **Date:** 2026-11-05.
- **AI Tool Used:** Codex.


Codex inspected and reproduced missing friendly movement, non-adjacent attacks,
duplicate construction and map/HUD desynchronization. Generated the campaign
command validation, movement budgets, pending battle transactions, AI resource
payments/development, save validation, HUD integration and regression suites.
The main agent reviewed the implementation and an independent bounded reviewer
identified modal recovery and completed-save issues, which were corrected.
**Testing Procedure:** The historical log reports Godot 4.5.2 and nine engine suites. Other entries report a different Godot version. Confirm the archived environment before comparing these results. The recorded run includes multi-turn simulations for all
six factions and rendered campaign/battle checks. **Student Review & Manual Modifications:** Human attribution was not recorded for this entry. Human playtesting remains
necessary for subjective balance and pacing.

### Entry: Roblox checkpoint recovery, visual redesign and Frontier Skirmish

- **Team Member:** Team Arsenal project. Individual review pending.
- **Date:** 2026-12-03.
- **AI Tool Used:** OpenAI Codex with Roblox Studio MCP.
- **Assistance Scope:** Guide cross-check, standalone recovery, turn guard and selection fixes, UI and art adaptations, optional faction selection and map polish.
- **Generated Output:** Roblox standalone places, synchronized scripts, checklist, recordings, contribution/defense references and architecture updates.
- **Student Review & Manual Modifications:** Independent team playtest, personal defense practice and attribution confirmation remain pending.
- **Testing Procedure:** Studio client full turn and restart, server rules suites, full live win and loss recorded with results, plus all five skirmish starts and first turns.

## Visual sandbox AI log

Codex configured MCP for Blender, authored the original procedural Blender kit and 5×5 board, implemented the Roblox review place, and captured Studio evidence. The Blender script, source scene, GLB, and local Roblox place are documented in [The Eastern Frontier](Roblox/visual-sandbox/README.md). The project owner subsequently approved Eastern Frontier V2 for CP3 integration. Independent classmate review remains pending.

For the second art pass, Codex expanded the terrain and villages, prepared the vertex-color GLB, imported the scene through Studio, and checked selection, framing, and frame timings. The original unit geometry and existing campaign were preserved.

## Checkpoint 3 entry

- **Date and person:** December 6, 2026. Codex, for Team Arsenal.
- **Tools:** Blender 5.2.2, Roblox Studio 0.749, Roblox Studio MCP, and Codex.
- **Scope and output:** Standard MeshPart campaign integration, seven new Blender miniatures, data-driven faction and map profiles, HUD and tutorial, group selection, combat presentation, Studio evidence, and playtest materials.
- **Human review and edits:** The project owner approved the Eastern Frontier V2 direction. Independent Checkpoint 3 classmate sessions and balance feedback are pending.
- **Testing:** Automated Studio replay using regular player commands, UI checks, server rule regressions, simulated phone layout, and desktop frame timing. See [verification notes](Roblox/checkpoint3/MANUAL_TESTING.md).

### Checkpoint 3 performance follow-up

- **Date and person:** December 6, 2026. Codex, for Team Arsenal.
- **Tools and output:** Roblox Studio MCP, MicroProfiler, and Scene Analysis. Added decoration culling, hover overlay reuse, incremental renderer updates, and a reproducible benchmark harness.
- **Review and testing:** Compared 12×12, 14×14, and 16×16 in Studio, reran campaign regressions, and verified the same-map restore. Independent device review remains pending. [Performance report](Roblox/checkpoint3/PERFORMANCE.md)

### Checkpoint 3 interface follow-up

- **Tools and attribution:** Codex and Roblox Studio MCP for Team Arsenal. This entry describes the revision documented in the December 6–7 integration and interface evidence. Individual student review is pending.

- **AI-assisted work:** Implemented the bottom command dock, contextual cards, command tooltips, and campaign setup. Reused imported Blender meshes for unit and settlement portraits.
- **Review and testing:** Captured before-and-after Studio screenshots and ran automated rules regressions. The test notes distinguish desktop input checks, simulator checks, and pending independent player sessions. [Verification notes](Roblox/checkpoint3/MANUAL_TESTING.md)

### Checkpoint 3 final campaign passes

- **Person and timing** Codex for Team Arsenal. Combat, pacing, settlement, audio and final art were in the December 7 audited working copy.
- **Tools and output** Codex, Blender and Roblox Studio MCP. Changes and evidence cover group orders, presentation, audio and synchronized Luau and place files. [Candidate and tests](Roblox/checkpoint3/PLAYTEST_CANDIDATE.md).
- **Human review** Individual student review, edits and peer execution are pending.

### Checkpoint compliance preparation

- **Person and date** Codex, December 7–8, 2026. Individual student review is pending.
- **Tools and output** Git, Python, Node.js, Studio MCP and Codex. Reconciled source/build paths, archived the root prototype and prepared evidence and reviewer forms.
- **Testing** The [CP2 ten-step checklist](Roblox/MANUAL_CHECKLIST.md) lists the Studio verification methods and actual results. Classmate and external results remain pending.
