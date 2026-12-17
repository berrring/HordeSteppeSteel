# Play the Roblox builds

Extract the repository ZIP and open the intended file using Roblox Studio **File → Open from File**. Press **Play → New campaign → Start campaign**. Use Studio sign-in if prompted. The launch and evidence references for all builds are in the [submission index](../SUBMISSION_INDEX.md).

[Horde 2.0 Alpha](Horde-2.0-Alpha.rbxlx) is the final submitted build. See the [release features](checkpoint3/CHANGELOG.md) and [QA record](checkpoint3/ALPHA_QA.md).

[Checkpoint1.rbxl](Checkpoint1.rbxl) has the authored twelve-province road map. [Checkpoint2.rbxl](Checkpoint2.rbxl) defaults to the 12×12 board with recruitment, construction and retreat. [Checkpoint3.rbxlx](Checkpoint3.rbxlx) uses imported Blender art, a first-turn tutorial and group orders. Use the [CP3-RC1 notes](checkpoint3/PLAYTEST_CANDIDATE.md) for review. [FrontierSkirmish.rbxl](FrontierSkirmish.rbxl) is the optional five-faction prototype using the CP2 rules. Rus remains the opponent. The 14×14 and 16×16 choices are optional maps.

Select an army or settlement. Teal marks reachable ground and red marks enemy targets. Use WASD/right drag, mouse wheel, Q/E and F for the camera. A click on an enemy sends the selected army's attack request. An out-of-range response keeps the selected unit. Session saves last until the Studio play session closes.

## Source and tests

- `checkpoint1/src` mirrors Checkpoint 1, `src` mirrors Checkpoint 2 and Frontier Skirmish, and `checkpoint3/src` contains the current Alpha source. The frozen CP3-RC1 source is available at its [recorded revision](checkpoint3/PLAYTEST_CANDIDATE.md).
- Run `Checkpoint1Rules.luau` and `Checkpoint1Presentation.luau` in the Server Command Bar during Play for the authored map. Start the campaign before the presentation check.
- Run `MatchSmoke.luau`, `Checkpoint2.luau`, `CampaignScenarios.luau` and `SkirmishFactions.luau` in the Server Command Bar during Play for the expanded rules. A Lune adapter can run the rules outside Studio with a substitute RNG.
- For CP3, use the appropriate shared suites and `checkpoint3/GroupMovementSmoke.luau` during Play. Follow the [CP3 manual checks](checkpoint3/MANUAL_TESTING.md) and check mesh and audio access on the presenting account.
- The optional [native model package](HordeSteppeSteel.rbxm) targets a clean Baseplate. Insert it in Workspace and run `print(require(workspace.HordeCampaignPackage.InstallAsPlace)())` before Play. The standalone files are the verified entry points. To rebuild the model after changing source run `npm ci` and `npm run build` from `Roblox/tools` using Node.js 24 or later.

[Checkpoint review](CHECKPOINT_REVIEW.md) · [CP1 checklist](checkpoint1/docs/CHECKPOINT_1_MANUAL_TESTS.md) · [CP2 checklist and recordings](MANUAL_CHECKLIST.md).
