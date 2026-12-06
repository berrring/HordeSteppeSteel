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
