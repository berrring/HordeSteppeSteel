# Engineering Decision Log — Horde: Steppe & Steel

ADRs 001–002 and the November 5 command contract are historical Godot records. ADR-005 supersedes their engine choice. See the [active build index](SUBMISSION_INDEX.md) for Roblox paths.

## ADR-001: Three-Province Scenario Isolation
- **Developer:** Aziret (Core Architecture Lead)
- **Date:** 2026-11-03
- **Status:** IMPLEMENTED & VERIFIED
- **Decision:** Added optional `scenario_mode: String = "full_campaign"` to `GameManager.start_new_campaign()`. When `"checkpoint_slice"` is requested, initializes 3 provinces (`sarai`, `crossroads`, `sarkel`), connects 2 roads, sets up starting armies, registers neutral clan faction, and applies Checkpoint 4 victory (capturing Sarkel) and defeat (loss of Sarai or turn > 30) conditions.
- **Context & Problem:** Instructor required freezing to a polished 3-province vertical slice for Checkpoint 4 without discarding or breaking the 12-province full campaign.
- **Alternatives Considered:** 
  1. Deleting 9 provinces from raw array (rejected: would destroy full campaign and fail 74 test baseline).
  2. Separate scene duplicate of GameManager (rejected: redundant code and state desync).
- **Why Selected:** Single parameter switch preserves backward compatibility, keeps all existing tests green, and allows seamless toggling between scenarios.
- **Files Modified:** `scripts/core/game_manager.gd`, `scripts/tests/test_godot_gameplay.gd`.
- **Verification Method:** Ran Godot headless verification suite; confirmed 81/81 assertions pass (74 baseline + 7 new checkpoint slice assertions).
- **Live Defense Demonstration:** Run `start_new_campaign("mongol", "checkpoint_slice")`, show 3 provinces in debugger, demonstrate capturing Sarkel triggers `"win"`. 

---

## ADR-002: Economy Rules Validation Service & Themed Presentation
- **Developer:** Ayaz (Economy & UI)
- **Date:** 2026-11-04
- **Status:** IMPLEMENTED & VERIFIED
- **Decision:** Created stateless `EconomyManager` (RefCounted) validation service for all construction and recruitment operations without mutating campaign dictionaries or owning mutable state. Integrated dynamic button reflection in `CampaignHUD` where built structures and unaffordable options are immediately disabled with descriptive tooltips. Implemented `assets/theme/game_theme.tres` and styled all HUD controls using the strict 5-color palette (Deep Steel Blue `#2B3A4A`, Bronze Gold `#DAA520`, Wood Brown `#5C4033`, Steppe Green `#6B8E23`, Snow White `#E8ECEF`).
- **Context & Problem:** Province building and unit recruitment previously allowed duplicate constructions and lacked client-side validation, leading to potential race conditions, desynchronization, and default unstyled gray Godot controls.
- **Alternatives Considered:** 
  1. Direct state mutation inside GameManager/HUD (rejected: violates separation of concerns, causes race conditions and UI desynchronization).
  2. Autoload singleton holding duplicate economy state (rejected: creates stale state caches and violates single source of truth).
- **Why Selected:** Pure RefCounted service has zero state, cannot cause desynchronization or race conditions, and can be queried safely by both UI and game controller.
- **Files Modified:** `HordeGodot/scripts/core/economy_manager.gd`, `HordeGodot/scripts/ui/campaign_hud.gd`, `HordeGodot/assets/theme/game_theme.tres`, `HordeGodot/scripts/tests/test_economy_validation.gd`.
- **Verification Method:** Ran Godot headless verification suites: `scripts/tests/test_economy_validation.gd` (20/20 passing) and `scripts/tests/test_godot_gameplay.gd` (86/86 passing).
- **Live Defense Demonstration:** Select province in Checkpoint slice, show Town Center button enabled, construct Town Center, verify button turns disabled with `[BUILT]` marker, empty wood reserves, and demonstrate other building buttons disable with tooltip explanation. 

---

## ADR-003: Grounded Combat Calculator Extraction
- **Developer:** Iskender (Combat Math & AI)
- **Date:** 2026-12-02
- **Status:** IMPLEMENTED; focused combat, smoke and campaign scenario tests passed in Studio.
- **Decision:** Roblox shared Combat calculates a pure structured result; Match validates and commits it. AI damage estimates call the same calculator. UI renders the committed result.
- **Context & Problem:** Damage was embedded in Match and results omitted unit types and retreat. The Roblox implementation supersedes the earlier engine proposal.
- **Alternatives Considered:** Separate AI/UI formulas (risk of divergence); calculator owning mutable campaign state (harder to preview and test).
- **Why Selected:** One deterministic calculation supports preview, AI scoring and server authority. Existing damage formula and spear bonus are preserved; reported damage is capped at remaining HP.
- **Retreat:** Surviving defenders at <=30% maximum HP choose the lexicographically first free adjacent friendly traversable tile farther from the attacker. No such tile means blocked retreat. Retreat spends remaining budgets; it does not capture territory. Horse archers keep their range advantage; infantry keeps its configured attack/defense values.
- **Files Modified:** Roblox shared Combat/Economy; server Match/AI; client Campaign; Config/Board/Renderer; native package and tests.
- **Verification Method:** Lune rules adapter: 19 smoke and 17 focused check groups, plus ordinary-action win/loss reference simulations. Studio reproduced the decisive win and loss and verified the live economy and turn guards. See Roblox/MANUAL_CHECKLIST.md.
- **Live Defense Demonstration:** Show horse-archer range, spear mounted counter, a surviving retreat and blocked escape, then inspect both unit types and damage in the combat report. Live victory and defeat recordings are linked in Roblox/MANUAL_CHECKLIST.md.

---

## ADR-004: Strategy camera and map topography

- **Dated evidence:** December 3, 2026, [Studio review](Roblox/CHECKPOINT_REVIEW.md).
- **Alternative and reason:** The earlier dual-mode camera required switching views and control sets. One strategy view keeps roads, terrain and selection in the same frame during orders.
- **Decision:** Use a raised perspective camera with pan, zoom, rotation and focus. Show terrain with native stepped plates and use labels, timber bridges, ford markers and ownership edges to support reading by shape as well as color.
- **Evidence:** The Studio check exercised selection and both campaign loops. The portable map and model checks are documented in Roblox/CHECKPOINT_REVIEW.md.

## ADR-005: Move to Roblox

- **Decision date and owners:** Roblox Studio is recorded as the active engine by the November 26 checkpoint. The formal migration decision date and individual approval still need Team Arsenal confirmation.
- **Rationale:** Studio supports a self-contained place with explicit client/server responsibilities and a repeatable in-editor demo.
- **Ported:** Authored province identities and roads, Mongol and Rus identities, the five-color palette, turn-based orders, resources and combat ideas. Checkpoint 2 adds centralized combat, retreat and the paid Rus AI.
- **Deferred:** Godot's separate tactical scene and replay, procedural audio, its dual-mode camera and persistent saves. The Godot code remains a reference.
- **Delivery:** Separate checkpoint places keep the authored campaign and the expanded board reproducible. The five-choice Frontier Skirmish is an optional sandbox outside the graded scope. See Roblox/CHECKPOINT_REVIEW.md.

- **Alternative and reason:** Keeping Godot as the active hand-in would retain its tools and scenes. The recorded Roblox delivery gives reviewers a single saved place and separates server rules from client presentation.

## 2026-11-05 — Historical Godot campaign command and turn contract

- Integrated Alen camera/terrain changes before campaign repairs.
- Godot remained the active implementation on November 5. The Unity plan supplied gameplay scope for the historical project. Both Godot scenarios remained available at that revision.
- Friendly orders move the entire army to an adjacent province; merging uses
  the lower remaining budget. The slowest unit determines movement, modified
  by faction and rounded up. Battles consume remaining movement.
- GameManager owns recruitment, construction and pending battle results. UI
  validation is advisory; the transaction validates again. Only one result can
  commit, with movement reserved before the march animation.
- AI pays both resource costs, develops income buildings and reinforces borders.
  Neutral checkpoint factions remain passive. Player income arrives after AI
  actions at the start of the next season.
- Save validation is transactional; old full-campaign saves without a scenario
  field remain supported. Loading also rebuilds the map and restores outcomes.
- Battle presentation uses one calculated outcome; manual damage buttons are
  hidden, with skip-report and retreat available during replay.

## Visual sandbox decision — local mesh batches

Build The Eastern Frontier as a separate Studio review place. Author separate reusable assets in Blender and keep a GLB export for exchange. For the review build, embed triangles and palette colors in the place and assemble four material-colored batches during Play. The first per-template import exceeded the Studio client mesh budget. Batching keeps the local review build independent of cloud asset IDs. A future campaign integration should use independently selectable models and measure graphics costs on target devices. [Pipeline and asset credits](Roblox/visual-sandbox/README.md)

### Revised Eastern Frontier import

The second sandbox uses Studio's GLB importer. A single vertex-colored primitive per source object keeps buildings and units separate without splitting them by color. The earlier batched place remains a comparison artifact. The revised place is a local review build pending art approval and target-device measurements.

### Checkpoint 3 campaign integration

The project owner approved Eastern Frontier V2 for Checkpoint 3 on December 6, 2026. Use Studio-imported mesh templates for the full campaign, retaining separate unit and settlement pivots. Keep the 12×12 Mongol versus Rus matchup as the primary campaign and describe alternative civilization rosters and architecture in shared data. Add selection groups for finding and cycling units. At integration, orders applied to one active army. The later pacing pass added server-validated group orders.

Keep saves for the running Studio session and defer persistent storage. Hold the balance values steady until the four independent classmate sessions provide evidence for adjustments. [Checkpoint 3 playtest plan](Roblox/checkpoint3/PLAYTEST.md)

### Checkpoint 3 rendering budget

Keep the approved Blender silhouettes in the main scene and cull only small decorative meshes. Reuse same-seed terrain and selection overlays to reduce scene churn. The matched foreground benchmark reached Studio's approximately 60 FPS ceiling before and after. The background control reproduced the previous low pacing even when board visuals were hidden. [Measurements](Roblox/checkpoint3/PERFORMANCE.md)

### Checkpoint 3 interface

Keep turn controls in a fixed bottom dock and reveal recruitment and construction shelves when requested. Use the approved Blender models for portraits and pair resource symbols with text. Keep the original Play-session saves, server validation, and per-army orders. The camera offsets the composition for the dock height while keeping the same pan, zoom, orbit, and focus controls. [Interface verification](Roblox/checkpoint3/MANUAL_TESTING.md)

## 2026-12-07 — Freeze CP3-RC1 and pin the verified CP2 file

Use one hashed place with matching Luau and seed 1811 for all four independent sessions. A moving build or different seeds would obscure comparisons. Give any later repair or balance adjustment a separate candidate ID. [CP3-RC1](Roblox/checkpoint3/PLAYTEST_CANDIDATE.md).

Use an immutable commit link and SHA-256 for CP2. Moving the historical tag would change the contents behind earlier links. [CP2 verified reference](Roblox/CP2_HAND_IN.md).

## 2026-12-16 — Publish a separate Horde 2.0 Alpha integration candidate

- **Decision:** Package the previously implemented Combat, Economy, World & Army Visuals, and UI & Gameplay Experience stages as `Roblox/Horde-2.0-Alpha.rbxlx`, keeping CP1, CP2, and CP3 academic files intact. Publish the Alpha on `main` after checking place syntax and matching each embedded Luau source with the repository source.
- **Reason:** The instructor's Checkpoint 4 calls for one stable release candidate while earlier checkpoint submissions remain available for grading and comparison.
- **Alternatives rejected:** Replace `Checkpoint3.rbxlx` in place (would invalidate the frozen CP3 reference); add new gameplay during the release and defense phase (outside the Dec 12 feature cutoff); rewrite the historical CP3 tag or commits (would alter prior evidence).
- **Source and record:** `Roblox/Horde-2.0-Alpha.rbxlx`, `Roblox/checkpoint3/src`, `Roblox/checkpoint3/ALPHA_QA.md`, commits `025d99f`–`174631f`.
- **Verification:** The Alpha `.rbxlx` parsed as XML and its 19 embedded Luau scripts matched source. Prior Studio tests remain historical evidence. A fresh reopen, complete campaign on this exact place, second-account access, and independent classmate sessions remain pending.

### 2026-12-17 — Verify the Alpha campaign without changing its rules

- **Decision:** Use the existing campaign command endpoint and focused QA scripts in the opened Alpha Studio place; keep the release branch limited to documentation and test evidence.
- **Reason:** Checkpoint 4 asks for a fresh Mongol start-to-finish run while freezing new gameplay features after Dec 12.
- **Alternatives rejected:** Add test-only gameplay hooks or alter balance during release verification (would change the candidate under review); report prior CP3 tests as current Alpha evidence (would misstate what was actually exercised).
- **Verification:** A fresh 12×12 Mongol vs Rus, seed 1811 campaign reached Mongol victory on turn 14 via legal campaign commands. Existing economy, client/server, match, movement and scenario checks passed; details and clip links are in `Roblox/checkpoint3/ALPHA_QA.md`. This is automated Studio verification, not a human playtest. Second-account, classmate, public publication and defense-rehearsal checks remain open.
