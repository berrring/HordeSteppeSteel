# Play the Roblox builds

Extract the repository ZIP. Open [Checkpoint1.rbxl](Checkpoint1.rbxl), [Checkpoint2.rbxl](Checkpoint2.rbxl), or [FrontierSkirmish.rbxl](FrontierSkirmish.rbxl) using Roblox Studio **File → Open from File**. Press **Play → New Campaign → Start Campaign**. The standalone places include the remotes and asset library. Use Studio sign-in if prompted.

Checkpoint 1 has the authored twelve-province road map. Checkpoint 2 defaults to the 12×12 board and includes recruitment, construction and retreat. Frontier Skirmish uses the same combat and economy with five selectable factions, different opening armies and color accents. Rus remains the opponent. The 14×14 and 16×16 choices are optional maps.

Select an army or settlement. Teal marks reachable ground and red marks enemy targets. Use WASD/right drag, mouse wheel, Q/E and F for the camera. A click on an enemy sends the selected army's attack request. An out-of-range response keeps the selected unit. Session saves last until the Studio play session closes.

## Source and tests

- `checkpoint1/src` mirrors the Checkpoint 1 standalone. `src` mirrors both later places.
- Run `Checkpoint1Rules.luau` and `Checkpoint1Presentation.luau` in the Server Command Bar during Play for the authored map. Start the campaign before the presentation check.
- Run `MatchSmoke.luau`, `Checkpoint2.luau`, `CampaignScenarios.luau` and `SkirmishFactions.luau` in the Server Command Bar during Play for the expanded rules. A Lune adapter can run the rules outside Studio with a substitute RNG.
- The optional [native model package](HordeSteppeSteel.rbxm) targets a clean Baseplate. Insert it in Workspace and run `print(require(workspace.HordeCampaignPackage.InstallAsPlace)())` before Play. The standalone files are the verified entry points. To rebuild the model after changing source run `npm ci` and `npm run build` from `Roblox/tools` using Node.js 24 or later.

[Checkpoint review](CHECKPOINT_REVIEW.md) · [CP1 checklist](checkpoint1/docs/CHECKPOINT_1_MANUAL_TESTS.md) · [CP2 checklist and recordings](MANUAL_CHECKLIST.md).
