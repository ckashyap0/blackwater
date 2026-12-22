# Pipe preload coverage | 22 December

Compared the nine recorded HallRack map IDs with the generated manifest at 45caa13. Each row covers colour, normal and roughness. Metalness IDs were missing from the original notes.

| Paint | Level3 | Level4 | Level5 | First Edit observation |
|---|---|---|---|---|
| Grey | 0/3 | 3/3 | 3/3 | Normal failed, other channels loaded |
| Blue | 0/3 | 0/3 | 0/3 | All channels loaded |
| Red | 3/3 | 3/3 | 3/3 | All channels loaded |

The manifest controller does not run in Edit. It could not have caused the observed grey failure. Blue loading in Edit says nothing about runtime preload coverage. The runtime effect of the missing entries remains unmeasured.

In AssetWarmupController, Start warms MaterialService first. _Collect records IDs in _seen before the batch runs. _Warm passes instances to PreloadAsync under pcall without checking per-asset outcomes. _WarmIds skips those same IDs, even when another floor lists them. The four-second floor rescan clears the root flag but retains _seen. An instance can still be queued for another unseen property. There is no deliberate retry of a failed map. Do not hand-edit the generated manifest.

## Recheck

1. Run `python tasks/R53_pipe_manifest.py` from the repository for historical coverage. The comparison ran successfully, including a synthetic JSON test for a shared failed ID across 12 channels.
2. In a fresh Game Edit session, run [the snapshot](R53_pipe_snapshot.luau) once and save the returned JSON as UTF-8. It reads current variant properties and checks each unique asset status once without initiating preloads. Selene passed. Neither bridge had a session, so the probe is untested in Studio.
3. Pass that JSON path as the first argument to the Python script. Columns 1 and 0 mean present and absent. A dash means no recorded value. Compare with the original IDs before attributing a failure to the same asset.
4. Confirm permissions separately if failure persists. Check the generator's handling of MaterialVariant references when it becomes available. Blue and grey contrast, neighbouring pipe clearance and game-light testing remain open. No assets, game scripts or shared materials changed.
