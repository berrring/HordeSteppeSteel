# Checkpoint 3 — The Eastern Frontier

## Horde 2.0 Alpha

Open [Horde-2.0-Alpha.rbxlx](../Horde-2.0-Alpha.rbxlx) in Studio and choose **New campaign**. The field guide practices selecting an army, moving, opening construction at Sarai, and ending the turn. **Skip** dismisses it at any step. See [final Alpha verification](ALPHA_QA.md) for the recorded Studio run.

- **Group all** selects all friendly armies. To assemble a smaller group, select each army and choose **Add to group**. With a group member active, click or tap a land hex to advance the group. Attacks still use the active army.
- Hover coral targets on desktop or tap them on touch to see the outcome. A second tap or **Attack** confirms a touch order. Construction still previews its plot.
- A friendly settlement's **Economy** panel separates **Develop** and **Market**. Tap a disabled card to see its requirement. The resource bar shows the balance and projected income for the next turn.

## World & Army Visuals 2.0

The Alpha reuses the imported meshes and includes a reusable flat hex for action highlights.

After repacking this variant from an import donor, run [PrepareWorldVisuals.luau](PrepareWorldVisuals.luau) once in Studio Edit and save. The preparation adds the client scenery template and makes the single hex template. No solid modeling runs while playing. [compose_visuals.py](compose_visuals.py) regenerates the three frontend dioramas from the Blender kit.

## Economy & City Development 2.0

Select a settlement and open **Economy** to see the next tier, its cost, market exchanges, and Silk Road status. The resource bar shows expected income on the next turn.

| Development | Requirements | Cost | Extra production over the previous tier |
| --- | --- | --- | --- |
| Village → Town | 4 population and 1 economic building | 10 gold, 12 food, 8 timber | +2 gold, +1 food |
| Town → City | 7 population and 2 economic buildings | 16 gold, 18 food, 12 timber | +2 gold, +1 timber |

Population grows by one per friendly turn, or two with a Farm, up to 4, 7, or 10 at each tier. Developing consumes the settlement's construction slot for that turn. Home terrain and pairs of matching owned neighboring tiles add local production. Farms, Timber Camps, and Markets gain another unit of their resource when the settlement has the corresponding terrain bonus.

A Town can build a Market for 7 gold and 8 timber. Markets allow one exchange per faction per turn at a rate of 4 for 2. Two owned Markets, including one at Silk Road Ford, automatically add 3 gold per turn. Losing either endpoint suspends the route once fewer than two eligible Markets remain.

## Archived Checkpoint 3 controls

Open [Checkpoint3.rbxlx](../Checkpoint3.rbxlx) in Roblox Studio, press **Play**, then choose **New campaign → Start campaign**. The primary game is the Mongol Khanate against the Rus. Start on 12×12. The setup also offers 14×14 and 16×16 boards with an optional numeric seed.

Select an army and click a teal marker to move. Gold marks the army receiving orders. Choose **Select all** or use **Group +** on individual army cards, then select an open land tile or crossing to advance the group. Armies head toward that tile within their own movement budgets and stop on separate tiles. On desktop, hover for a preview of where they will stop. If an army still has a legal order after moving or attacking, it stays active. When it runs out of orders, the next available army is highlighted.

Hover over a coral target on desktop to preview damage, then click to attack. On touch, tap a target to open its preview and tap it again or choose **Attack** to commit. Construction still marks the exact slot. Confirm by tapping the tile again, pressing Enter, or choosing **Build**.

Army badges show unit type and health. The faction stripe distinguishes your armies from the Rus, and a dim badge with a dash marks a spent army. Rus turns resolve together with brief hit markers. Change **Animation speed** in the pause menu to cycle through **Normal**, **Fast**, and **Instant**. The setting lasts for the current play session.

Click a settlement to see its income, defense, and completed upgrades, then open **Recruit** or **Build**. Scroll or swipe across the cards when needed. The construction preview shows the building at its exact plot and lists its cost and benefit. Buildings appear beside the landmark as they are completed. The top bar shows empire-wide balances and income, and the action feed reports changes to holdings and income after an order.

The pause menu saves and restores a checkpoint within the current Studio Play session. Closing Play clears it. Checkpoint 3 keeps session checkpoints and defers persistent saves.

## Build pipeline

- The server imports no new geometry at runtime. It clones a library of 35 Studio-imported MeshPart templates and applies the campaign layout. The 12×12 seed 1811 opening contains 259 active MeshParts sharing 26 mesh IDs.
- The menu and cards frame the same imported mesh IDs in lightweight ViewportFrames. The packer embeds portrait templates in ReplicatedStorage, and the client only creates portraits for the current screen or card shelf.
- Sarai uses the council ger with a felt quarter. Novgorod uses the timber hall with a smaller timber quarter. Both reuse the imported Blender kit for separate farms, timber yards, and gate forts. Completed plots are added to the settlement model while its landmark and selection bounds stay in place.
- The base GLB is [HordeVisualSandbox.glb](../visual-sandbox/HordeVisualSandbox.glb). Generate the additional meshes with `blender --background --factory-startup --python export_extensions.py` from this folder. Import the two GLBs into a Studio donor based on `EasternFrontier.rbxlx` following the [import guide](../visual-sandbox/README.md). Keep the imported scene models and their names. Save that donor locally as `.rbxlx`.
- Run `python pack_checkpoint3.py path/to/donor.rbxlx --output ../Horde-2.0-Alpha.rbxlx` from this folder. It embeds the imported MeshParts and Luau. Open that file, run the preparation script above, and save. The academic place remains available separately.
- Studio rendered the meshes with the account used to import them. Verify a clean download with the account that will present the game. Other accounts may need approved mesh access or to import the supplied GLBs under the intended owner.

## Checkpoint materials

[CP3-RC1](PLAYTEST_CANDIDATE.md) identifies the archived review build. See the [submission index](../../SUBMISSION_INDEX.md) and [Alpha changelog](CHANGELOG.md) for the final delivery.

[Four-classmate playtest sheet](PLAYTEST.md) · [Asset credits](ASSET_CREDITS.md) · [Manual verification and interface screenshots](MANUAL_TESTING.md) · [Performance measurements](PERFORMANCE.md)

[Audio settings and source credits](AUDIO.md) · [Studio gameplay with sound](evidence/audio/settlement-audio.mp4)

[Final visual comparisons](VISUAL_POLISH.md)
