# Checkpoint 2 — December 3, 2026

Status recorded December 2. Automated rules checks ran with Lune 0.11.2. Studio
visual checks and recordings remain unverified; no videos are included.

## Automated checks

- [x] All production Luau files compile.
- [x] MatchSmoke: 19 groups pass, including nine connected boards, costs,
  occupancy, wrong-turn rejection, both capital outcomes and repeated AI turns.
- [x] Checkpoint2: 17 groups pass, including pure combat, retreat/blocked escape,
  mounted counter, affordability reasons, duplicate spending, paid Rus actions,
  adjacent attacks, border fortress and no free units for an impoverished AI.
- [x] Reference campaign controllers: active Mongol victory on turn 11; idle
  Mongol defeat on turn 6, size 12, seed 1811, using ordinary Match/AI actions.
- [x] Native model rebuilt; 11 production script sources match the source tree;
  two shared modules added; unrelated asset chunks preserved byte-for-byte.

Lune's test adapter uses a substitute deterministic RNG. These turns and terrain
are reference results, not promises for Roblox Random. Re-run the suites in
Studio before signing off engine behavior. Rule fixtures are not campaign videos.

## Studio import and rules

1. Import the updated `HordeSteppeSteel.rbxm` into a clean Baseplate Workspace.
2. With Play stopped, run `print(require(workspace.HordeCampaignPackage.InstallAsPlace)())`.
3. Save the place, press Play, then run each test file except RunHeadless in the
   Server Command Bar. Use a fresh test state; tests do not modify the live match.

- [ ] Import/install succeeds with no missing module errors.
- [ ] MatchSmoke, Checkpoint2 and CampaignScenarios pass with Roblox Random.
- [ ] A horse archer can fire from range two; Rus infantry and spearmen cannot.
- [ ] A survivor at 30% HP or less retreats only to an empty adjacent friendly
  traversable tile farther from its attacker; blocked retreat is reported.
- [ ] Damage, both unit types, losses and retreat appear in the details panel.
- [ ] Retreat animation and occupancy agree; dead units disappear.

## Economy and HUD

- [ ] Select Sarai, construct Farm; its button disables with “Already built.”
- [ ] A different construction disables with the city’s per-turn reason.
- [ ] Rapidly repeat construction: one structure and one charge only.
- [ ] Spend resources; unavailable actions show the missing resource and amount.
- [ ] Block recruitment tiles or reach army limit; the relevant reason appears.
- [ ] End turn; resources refresh, Rus spends resources, next-turn buttons refresh.
- [ ] At small window sizes the city panel scrolls and reasons remain readable.

## Map

- [ ] Steel river is impassable outside labeled crossings.
- [ ] Gold FORD costs two movement; wooden BRIDGE with rails costs one.
- [ ] Gold Mongol and snow Rus boundaries are readable; city names identify sides.
- [ ] Forest props, mountain height and crossing labels supplement color.
- [ ] New map surfaces/borders use steel, gold, snow, wood and steppe base colors.

Existing decorative models retain their art colors; faction setup cards for
future factions retain their identity colors. This does not recolor every asset.

## Record a lost campaign

Start size 12, seed 1811. Start screen recording before New Campaign. Leave the
starting army idle, end turns, and show Rus movement, recruitment and eventual
Sarai capture. Finish on the defeat screen. Record the actual turn count rather
than assuming the headless reference count. If Studio's RNG produces a different
outcome, record it and adjust this scenario after playtesting.

- [ ] Complete live defeat recording, including unedited final capture.

## Record a won campaign

Start size 12, seed 1811. Recruit heavy cavalry when affordable, infantry as a
fallback, and build farms. Advance through the labeled central bridge, attack
exposed low-health targets, capture forward settlements and recruit there.
Use horse-archer range and spearmen against mounted targets. Clear Novgorod’s
garrison, then move onto its tile. The reproducible reference controller is in
`tests/CampaignScenarios.luau`; its live suitability still needs playtesting.

- [ ] Complete live victory recording ending on the Novgorod victory screen.
- [ ] Attach both recordings to the hand-in and replace pending status with results.

## Is the AI surprising or unfair?

Rus can switch from conquest to reinforcing any threatened owned settlement,
build a paid fortress, and exploit an empty capital. Retreat can unexpectedly
open a settlement for capture. These use shared costs, movement and battle rules.
Both sides currently see the whole board: there is no fog of war. Rus has its
documented settlement-defense and forest-income faction bonuses; Mongols have
mounted mobility and steppe food bonuses. No extra AI resources are injected.

- [ ] Observe border response, read combat reports, and confirm these decisions
  are understandable during human play. Subjective fairness is not signed off.
