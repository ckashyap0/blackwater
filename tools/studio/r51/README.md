# R51 Room 1 import scripts (2026-12-16)

The scripts that put the art/hq Room 1 kits into Studio, kept as they ran. Some paths point at the old
session scratchpad: pass your own folders, or edit the constants at the top.

- `smcplib.py`, `lx.py`: StudioMCP.exe client (`python lx.py file.lua`, `python lx.py --tool <name> '<json>'`). `../studio_bridge.py` is the tidy version.
- `upload.py`: resumable map/FBX uploader through `open_cloud_invoke`; writes `upmap.json` (file -> asset id, `SKIP_BLACK`, `DUP:<path>`).
- `gen_kit.py <deliveryFolder> <rawModel> <kitName>`: builds the Luau that turns an inserted FBX into a kit in `ServerStorage.R51_Kits` (manifest sizes and pivots, SurfaceAppearance, emissive masks, `BWGlowEmissive`, `L2H_` names).
- `place_b2.lua`, `place_b3.lua`: swap old props for kit parts on the old pivots, back up to `ServerStorage.BackupR51`.
- `lamplight.lua`: moves a shade lamp's SpotLight to an invisible part under the bulb.
- `pc.lua`: runs `tools/studio/PropCheck.luau` on Level2_R50.
- `rl_apply.lua` / `rl_restore.lua`: apply runtime lighting in Edit for captures, then restore (stash `ServerStorage._R51LightStash`).
- `cap.py <shots.json> <outdir>`: screen_capture saver.
- `deskray2.py`: Blender headless ray test of real mesh contact (Studio rays see the Box collision).
