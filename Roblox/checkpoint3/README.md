# Checkpoint 3 — The Eastern Frontier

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
- Run `python pack_checkpoint3.py path/to/donor.rbxlx` from this folder. It embeds the imported MeshParts and the Luau under `src` into the Checkpoint 3 place. Keep the separate unit and building pivots so they can be selected or animated independently.
- Studio rendered the meshes with the account used to import them. Verify a clean download with the account that will present the game. Other accounts may need approved mesh access or to import the supplied GLBs under the intended owner.

## Checkpoint materials

Use [CP3-RC1](PLAYTEST_CANDIDATE.md) for all four independent classmate sessions and [the submission index](../../SUBMISSION_INDEX.md) for checkpoint delivery.

[Four-classmate playtest sheet](PLAYTEST.md) · [Asset credits](ASSET_CREDITS.md) · [Manual verification and interface screenshots](MANUAL_TESTING.md) · [Performance measurements](PERFORMANCE.md)

[Audio settings and source credits](AUDIO.md) · [Studio gameplay with sound](evidence/audio/settlement-audio.mp4)

[Final visual comparisons](VISUAL_POLISH.md)
