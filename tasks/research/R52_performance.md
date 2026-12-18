# R52 research: performance, smoothness and "feels laggy" (2026-12-17)

Scope: BlackWater Game place (big indoor floors, baked MeshParts, many Point/Spot lights, Future lighting, particles, invisible colliders). Goal: better visuals and smoother animation without losing FPS, phones included.
Read-only research. Nothing in Studio or the repo changed. Repo facts below come from a grep of `places/game/src` on 2026-12-17.
Builds on `tasks/research/R51_lighting.md` (lighting tiers spec) and the existing `Controllers.LightingTiersController` + `Utilities.MobilePerf`.

Main sources:
- Identify issues: https://create.roblox.com/docs/performance-optimization/identify
- Improve performance: https://create.roblox.com/docs/performance-optimization/improve
- Design for performance: https://create.roblox.com/docs/performance-optimization/design
- MicroProfiler: https://create.roblox.com/docs/studio/microprofiler
- MicroProfiler tag table: https://create.roblox.com/docs/studio/microprofiler/tag-table
- Script Profiler: https://create.roblox.com/docs/studio/optimization/scriptprofiler
- Instance streaming: https://create.roblox.com/docs/workspace/streaming
- Future Is Bright Phase 3 (shadow costs): https://devforum.roblox.com/t/future-is-bright-phase-3-released/878634
- Occlusion culling live: https://devforum.roblox.com/t/occlusion-culling-now-live-in-roblox-client/3300953
- SLIM: https://about.roblox.com/newsroom/2025/12/introducing-roblox-slim-scalable-lightweight-interactive-models
- Maximum Framerate setting: https://devforum.roblox.com/t/introducing-the-maximum-framerate-setting/2995965
- Server Authority docs: https://create.roblox.com/docs/projects/server-authority
- Particle emitters: https://create.roblox.com/docs/effects/particle-emitters

---

## (a) Measuring workflow, step by step

Rule: measure on the real client, never trust Studio numbers. Studio runs server and client in one process, so frame rate and memory read worse (and differently) than a live client (design page). Pick one baseline phone and one baseline PC and test on both every round.

1. **Fix the test setup.**
   - Published place, real client, a known spot on each floor (lift landing, biggest hall, blackout scene, Marty cut).
   - In the client settings set graphics quality to maximum for a worst-case read. The frame rate manager otherwise lowers quality and hides the cost (identify page).
   - Note the player's Maximum Framerate setting. Choices are Default (60), 60, 120, 144, 240 (framerate setting post). At 240 some RunService events report dt = 0 now and then (https://devforum.roblox.com/t/runservice-delta-times-are-occasionally-0-at-240-fps/3134880).
2. **Quick numbers.**
   - Shift+F5: debug stats summary (FPS, frame time). Shift+F2: render stats (draw calls, triangles, timing). Shift+F3: network / data ping. Ctrl+Alt+F7 (Cmd+Opt+F7): Performance Stats overlay with total memory (identify page). [UNCLEAR] Shift+F4 physics stats, not in the docs I read.
   - In Studio: Window > Performance > Stats, and Render Stats > Timing for draw calls (improve page).
3. **Client frame breakdown: MicroProfiler.**
   - Ctrl+F6 (Cmd+F6) on desktop or in Studio. On a phone: Settings > MicroProfiler on, then open the shown IP:port in a browser on the same Wi-Fi (for example `<ip>:1338/90` for 90 frames) (MicroProfiler page).
   - Frame bar colours: orange = worker jobs (scripts, physics, animation) longer than render; blue = render thread is the bottleneck (object count, movement, lighting); red = render bound and GPU wait over 2.5 ms (complexity, texture size, effects).
   - Pause (Ctrl+P), click a tall bar, open Detailed mode, Ctrl+F to search labels. Dump to HTML (Dump menu, saved to `%LOCALAPPDATA%\Roblox\logs`) so the two owners compare the same frame.
   - Wrap our own hot code in `debug.profilebegin("BW_<name>")` / `debug.profileend()` so it shows as a named label.
4. **Labels to look for (tag table).**
   - Render: `Prepare/UpdatePrepare/updateInvalidParts` (parts whose properties changed this frame), `Perform/Scene/computeLightingPerform` (lights near camera), `ShadowMapSystem` and `Scene/Shadows` (shadow maps, quality 4+), `LightGridCPU` (voxel lighting at low quality), `Id_Opaque` / `Id_Transparent`, `updateParticles`, `Pass3dAdorn` (BillboardGuis), `Present/waitUntilCompleted` (waiting on GPU: GPU bound).
   - Scripts: `Heartbeat/RunService.Heartbeat`, `fireBindToRenderSteppedCallbacks` / `RenderStepped`, `WaitingHybridScriptJob` (resumes waits about 30 times a second), `GC` (Luau garbage collector).
   - Physics: `physicsStepped`, `worldStep/stepContacts`, `stepWorldThrottled` (engine overloaded), `assemble`, `SpatialFilter/filterStep` (often from network ownership changes).
   - Animation: `stepAnimation`, `stepHumanoid`. `updateInvalidatedFastClusters` over 4 ms means skinned or resized models rebuild too often (improve page).
   - Network: `Replicator/ProcessPackets`, `Dispatch Data Senders`, `Allocate Bandwidth and Run Senders`.
5. **Scripts: Script Profiler** (Developer Console F9 > Script Profiler, or Studio). Record 10 to 30 s in a heavy scene; it lists CPU time per function for all running scripts. Units: English docs say microseconds; other pages say ms [UNCLEAR], check in Studio.
6. **Memory: F9 > Memory tab on the client.** Watch `PlaceMemory > GraphicsMeshParts`, `GraphicsTexture`, `Sounds`, plus `LuaHeap`, `InstanceCount`, `PlaceScriptMemory`. Climbing LuaHeap or InstanceCount across floors means leaked connections or tables (identify + improve pages).
7. **Server.** F9 > Server Jobs > Heartbeat Steps Per Sec (should sit at 60). Server MicroProfiler: Ctrl+F9 > MicroProfiler > Server tab, record up to 60 frames. Server Stats tab for ping.
8. **Ping and replication.** Studio Network Simulation (Alt+S) to add 150 to 250 ms and check how sprint, crouch, doors and jobs feel. Data ping (Shift+F3) much higher than network ping means replication queues are backed up.
9. **Device emulation.** The Studio device emulator is right for aspect ratio and controls, wrong for memory and speed (design page). Use it for HUD layout only; judge FPS on a real phone.
10. **Before and after.** Same spot, same camera, same quality level, 3 captures each. Write the numbers into the round's task file.

---

## (b) Levers ranked by typical payoff for BlackWater

Ranking is my judgement from the docs plus BlackWater's content (indoor, light-heavy, mesh-heavy). Confirm with step (a) before acting.

### Render (usually the biggest win here)
1. **Shadowed lights.** "Shadowed lights are significantly much more expensive than their non-shadowed counterparts" and per-pixel and shadowed lights are both limited per frame (Phase 3 post). Cost order: spot (narrow angle, under about 120 degrees) cheapest, then SurfaceLight, PointLight shadows most expensive by a clear margin; a wide spot costs nearly as much as a point. No official "safe count" exists. Community reports show trouble from about 16 shadowed PointLights in view [UNCLEAR, anecdotal]. Shadows are off entirely below quality level 4 (improve page; one forum report says below 5 [UNCLEAR]). Our T1 budget of 6 nearest shadowed lamps (12 in blackout) fits this; prefer converting hero shadow lamps to narrow SpotLights.
2. **Light count and Range.** `computeLightingPerform` scales with lights near the camera. Cut Range to what the pool needs, disable lights per room when nobody is near, never animate many lights at once (flicker on one or two). Moving lights are costlier than static ones (Phase 3 thread).
3. **Draw calls.** The main render overhead (improve page). Example target from the docs: under 1,000 draw calls and 1M triangles for their example device (design page). Instancing merges meshes into one call when they share the same mesh content and the same SurfaceAppearance or TextureID (or the same material when neither). The same mesh uploaded twice breaks instancing: upload once, duplicate in Studio. Our per-cell bake (R46e) made one mesh per material/colour bucket per 16 or 32 stud cell: good for call count, but each baked mesh is unique, so nothing instances across cells. Fine as long as Shift+F2 stays under budget.
4. **CastShadow on small parts.** Set `CastShadow=false` on small, distant, highly transparent and minor parts; it cuts `Scene/Shadows` and shadow-map work (improve page + tag table). Invisible colliders (`R46Collider`, Transparency 1) should have `CastShadow=false` [UNCLEAR whether a fully transparent part still renders into shadow maps; set it off anyway, it costs nothing].
5. **Transparency and overdraw.** Avoid values between 0 and 1 and stacked transparent layers (design page). Occlusion culling only works for fully opaque meshes, so transparent SurfaceAppearances are never culled (occlusion thread).
6. **Particles.** Each emitter caps at 400 particles/s (100/s on mobile) (particle docs). Cost is mostly overdraw: big, long-lived, screen-filling sprites. Lower Rate, Lifetime and Size; stop emitters out of range. Changing ParticleEmitter properties often is costly (improve page). LightEmission is additive blending; claims that it costs more are unverified [UNCLEAR]. MobilePerf already scales Rate 1 / .5 / .25 by tier.
7. **Textures and memory.** Keep most images 512x512 or below and minor ones 256 or below; memory scales with pixels, so 1024 costs 4x a 512 (improve page). Use `SurfaceAppearance.Color` tints instead of extra maps. Built-in materials use far less memory than custom textures (design page). Our 2048 hero maps: keep them few and only on things seen up close.
8. **RenderFidelity / CollisionFidelity.** `RenderFidelity` Automatic or Performance instead of Precise for triangle LOD. `CollisionFidelity` Box is cheapest, then Hull; Default and Precise are expensive. Use invisible box colliders for big meshes (which R46 already does) (improve page).
9. **Culling.** Frustum and occlusion culling are on by default (improve page). Occlusion culling shipped to the live Windows client in Dec 2024 with other platforms following through 2025 (occlusion thread). Helps most indoors with many rooms; needs opaque meshes; costs some CPU on its own threads. Indoors, a manual room/portal system (lights and emitters off in rooms far from the camera) still helps (improve page).
10. **Streaming and LOD.** StreamingEnabled is the largest client-memory lever. `StreamOutBehavior=Opportunistic` lowers memory; keep `StreamingMinRadius` 64; `ModelStreamingBehavior=Improved` is recommended; avoid `Persistent` models (streaming page). `Model.LevelOfDetail = SLIM` gives lightweight far versions of static models (SLIM post, Dec 2025); avatars and dynamic models are later work. For BlackWater the floor is cloned into `Runtime.DescentEnvironment` at run time, so streaming behaviour of that clone needs testing [UNCLEAR]; many of our scripts assume floor parts exist on the client, so turning streaming on is a big change, not a toggle.
11. **Post-processing.** Docs only say low quality levels turn some post effects off and quality scales them (QualityLevel enum docs, https://create.roblox.com/docs/reference/engine/enums/QualityLevel). No official per-effect cost numbers found [UNCLEAR]. Treat Bloom, DepthOfField and SunRays as moderate full-screen passes; Atmosphere is cheap indoors [UNCLEAR].

### Scripts
1. **Per-frame callbacks.** Keep RenderStepped/PreRender/BindToRenderStep for camera and things tied to the view; throttle the rest (improve page). Repo count: about 100 Heartbeat/RenderStepped/BindToRenderStep hits across the Game place. Many are fine; the risk is the sum. Use the Script Profiler to rank them.
2. **Property writes every frame.** Each written part lands in `updateInvalidParts`. Skip writes when the value did not change (HazardController line 1630 already does this for WalkSpeed).
3. **GC hitches.** Temporary tables, closures and string building in hot loops feed `GC`. Reuse tables, avoid `GetDescendants()` scans per frame.
4. **Instance churn.** Creating or destroying big trees replicates heavily and stalls (improve page). Pool Sounds, effect parts and Marty rigs; pre-create on floor load in chunks with `task.wait()`.
5. **Connections.** Disconnect everything; `CleanupScope` covers controllers. Watch InstanceCount between floors.
6. **Parallel Luau / native code.** For pure maths (line-of-sight batches for MartyDirector, black-water reach checks). Low priority.

### Physics and network
1. **Turn off what is not needed.** `CanCollide`, `CanTouch`, `CanQuery` false on decorative parts; collision geometry stays in memory otherwise (improve page). Baked `Bake_*` meshes already have no collision; check `CanTouch`/`CanQuery` too.
2. **Anchor everything static.** Unanchored loose props cost physics and ownership work.
3. **No server tweens or per-frame server CFrame writes.** Server TweenService replicates every frame, causing jitter and traffic; tween on the client (improve page). Repo: `Level5Floor` line 106 tweens on the server, and `ElevatorService` line 689 swings the yard gate with `PivotTo` from the server step [UNCLEAR how often it runs]. The lift doors already moved to client-side curves (Nov 13).
4. **Network ownership.** Frequent ownership changes show as `SpatialFilter/filterStep` (tag table). Set once, leave it.
5. **Remotes.** Send on change, not every frame; throttle input remotes (improve page). Sprint re-sends every 0.5 s while held: fine.
6. **Humanoids.** Disable unused HumanoidStateTypes; static NPCs can use AnimationController; run NPC animation on the client and only near players (improve page). Relevant for Hale and Marty copies.

---

## (c) "Feels laggy" causes that are not FPS

1. **Server-owned movement speed (likely the biggest one in BlackWater).** `CharacterService:_Step` runs every 0.1 s on the server and sets `Humanoid.WalkSpeed` (line 276). The client asks to sprint or crouch by remote. So sprint, crouch and slow-downs take one full round trip plus up to 100 ms before the character changes speed. At 150 ms ping that is up to 250 ms of input lag on every sprint press. Fix: predict on the client (set WalkSpeed locally at once from the same rules), and let the server validate and correct only when it disagrees. Character physics are client-owned by default, so a client WalkSpeed change takes effect immediately. [UNCLEAR: confirm with Network Simulation in Studio before changing.]
2. **Server Authority mode.** If `Workspace.AuthorityMode` is ever set to Server, default movement goes through prediction and rollback; mispredictions cost resimulation, and one report says input delay grows with player count at high ping (Server Authority docs; https://devforum.roblox.com/t/server-authority-input-delay-scales-with-player-count-at-high-ping/4763481). The repo has no `AuthorityMode` hit, so it is likely off. Keep it off for this game.
3. **Camera on the wrong step.** Camera code must run in a render-step bind, not Heartbeat, or the view lags one frame and stutters. BlackWater already binds `EHCamera` at Camera+1, sway at Camera+3, walk bob at Camera+4 with an undo at Camera-1, shake at Camera+3. Order is sane. Watch for two writers on the camera in one frame (sway and shake both at +3) [UNCLEAR whether they fight].
4. **Frame pacing hitches.** Average FPS can look fine while single long frames (GC, a big `Clone()`, a `GetDescendants()` scan, a burst of `Instance.new`, texture streaming in) make movement hitch. Look for isolated tall bars in the MicroProfiler, not the average.
5. **dt mistakes.** Animation or bob that assumes 60 FPS runs fast at 144/240 and slow on phones. Always use dt, clamp it (project rule: 1/30 s or less), and guard dt = 0 at 240 FPS (framerate post).
6. **Server-driven visuals.** Anything the server moves (tweens, gate swings, Marty moves) arrives in replication steps and looks choppy. Drive the motion on each client from a start time attribute (`GetServerTimeNow`), as GateCut and the lift doors already do.
7. **Animation replication.** Other players' animations and positions arrive interpolated, so they look a little late; that is normal. Our own character animation is local and should feel instant. Long Animator chains with many KeyframeReached callbacks cost `stepAnimation`.
8. **Input path.** Touch controls that wait for a server reply before showing feedback feel dead. Show local feedback (sound, button state, progress bar) at once; let the server confirm.
9. **Studio itself.** Studio playtests feel worse than the live client. Judge lag in the published game.

---

## (d) Quality-tier design for BlackWater

Start from what exists: `LightingTiersController` (T1 PC/console, T2 touch, T3 low; median frame time over 10 s above 30 ms steps down, back up after 30 s under 20 ms; player pref `EHLightingPref` Auto/High/Medium/Low; Studio `BWForceTier`) and `MobilePerf` (particle Rate scaling). Grow it into one `QualityTier` owner instead of adding a second system.

**Detecting the device.**
- Do not key effects off `UserGameSettings.SavedQualityLevel`. The docs say it interferes with automatic scaling (design page), and on Automatic it reads `Automatic`, not the real level (https://create.roblox.com/docs/reference/engine/enums/SavedQualitySetting, https://devforum.roblox.com/t/how-to-detect-what-automatic-has-set-graphics-quality-to/1614362). If a player has picked a fixed level 1 to 3, it is fine as a hint to start at T3 [UNCLEAR whether the docs' warning covers that use].
- Start tier: `UserInputService.PreferredInput` Touch or TouchEnabled without keyboard -> T2, else T1. Then let measured frame time move it (already done). Add a "Graphics: Auto/High/Medium/Low" option in the existing settings UI (it already writes `EHLightingPref`).
- Never change tiers during a camera cut or a chase; queue the change.

**What each tier scales** (T1 / T2 / T3):

| Item | T1 PC | T2 phone | T3 low |
|---|---|---|---|
| Shadowed lamps near camera | 6 (12 in blackout) | 2 hero lamps | 0 |
| Own flashlight shadow | on | on | off |
| Lamp Range multiplier | 1.0 | 0.85 | 0.7 |
| Lamps on far from camera (room cull) | within 140 studs | within 90 | within 60 |
| Particle Rate | x1 | x0.5 | x0.25 |
| Particle Lifetime / Size cap | authored | authored | x0.7 |
| Bloom (FixtureBloom) | on | on, lower Intensity | off |
| DepthOfField / SunRays in cuts | on | off | off |
| ColorCorrection grade | on | on | on (cheap, keeps the look) |
| Head bob / sway | full | full | full (cheap, keeps feel) |
| Decorative loops (flicker, fans, CRT static) | 60 Hz | 30 Hz | 15 Hz or static |
| Marty peek / glitch effects | full | full | no extra emitters |
| CastShadow on minor dressing | authored | off under 2 studs | off under 4 studs |

Notes:
- Keep cheap things that carry the mood on every tier: ColorCorrection, fog/Atmosphere density, camera bob, sound. Cut expensive per-pixel things first: shadows, light count, overdraw.
- Every scaled property keeps its authored value in a table (as `LightingTiersController` does) so a tier change or leaving a floor restores it.
- One owner per property: LightingTiersController owns `Light.Shadows`, MobilePerf owns `ParticleEmitter.Rate`, beats/blackouts own `Enabled`/`Brightness`. Range and CastShadow need one named owner too, or two systems will fight.
- Spread tier changes over several frames (a few hundred instances per frame) so the change itself does not hitch.

---

## (e) Top 10 recommendations

1. **Measure first.** One MicroProfiler dump per floor on a baseline phone and a PC at max quality, plus Shift+F2 draw calls and F9 memory. Put the numbers in a round file. Without this every fix is a guess.
2. **Predict sprint and crouch speed on the client.** Set WalkSpeed locally the moment the input lands; the server keeps validating. Most likely cause of "movement feels laggy". Test with Alt+S at 150 to 250 ms first.
3. **Audit shadowed lights per floor.** Count lights with `Shadows=true` in each big room. Convert hero shadow lamps to narrow SpotLights (under 120 degrees), keep PointLights shadowless.
4. **Cut light Range and add room culling.** Lights and emitters off in rooms far from the camera, on the client, through the tier owner.
5. **CastShadow off on minor and invisible parts.** All `R46Collider` parts, small dressing, decals-on-parts, glass. A one-off Studio script with a backup attribute.
6. **Move server visuals to clients.** Replace the `Level5Floor` server tween and any server-step `PivotTo` animation (yard gate) with a server timestamp plus client curves.
7. **Throttle and merge per-frame client loops.** Use the Script Profiler to find the top 10 Heartbeat/RenderStepped users; move non-camera work to 10 to 30 Hz, skip unchanged property writes, replace deprecated `RenderStepped` with `PreRender` or BindToRenderStep when touched.
8. **Particles: smaller, shorter, fewer.** Cap Size and Lifetime on big smoke/steam emitters, stop emitters out of range, avoid emitters that fill the screen near the camera.
9. **Texture budget.** List every SurfaceAppearance map over 1024; keep 2048 only on hero props seen up close; check `GraphicsTexture` memory on the phone.
10. **Grow the tier system, do not fork it.** Extend `LightingTiersController` into the table in (d), add Range, room cull, post-effect and decorative-loop rate rows, with a player setting.

---

## (f) Traps

- Studio FPS and memory are not the client's. Judge in the published game on a real phone.
- `SavedQualityLevel` reads `Automatic` for most players, and Roblox says not to drive visuals from it.
- Turning StreamingEnabled on breaks scripts that expect floor parts to exist on the client. It is a project, not a checkbox; WaitForChild or Atomic models everywhere first.
- Occlusion culling ignores transparent meshes, and it does not cull lights that light visible surfaces [UNCLEAR], so it will not save a light-heavy room.
- Re-uploading the same mesh breaks instancing and doubles memory. Upload once and duplicate in Studio.
- Server TweenService and server per-frame CFrame writes look choppy and flood replication.
- Two systems writing the same property (shadows, Rate, Range, camera CFrame) fight and flicker. One owner per property.
- Changing tier settings on thousands of instances in one frame causes the hitch you are trying to remove. Chunk it.
- dt can be 0 at 240 FPS and huge after a hitch: guard and clamp.
- Wide SpotLight shadows cost as much as PointLight shadows.
- Particle Rate is capped at 100/s per emitter on mobile anyway; raising Rate for PC can make phone and PC look very different.
- `RenderStepped` is deprecated; new code uses `PreRender` or BindToRenderStep. Don't rewrite working files just for this.
- Frame rate averages hide hitches. Look at the worst frames.
- Enabling Server Authority changes movement to prediction and rollback; do not flip it on to "fix lag".
- The automatic tier step-down needs hysteresis (already 10 s / 30 s) or it will flap between tiers.

## Open questions [UNCLEAR]
- Real shadowed-light count per room on F2 to F5: needs a Studio count script.
- Whether `R46Collider` parts (Transparency 1) cost shadow-map time.
- Script Profiler time units (us vs ms).
- Exact post-effect costs and what each quality level disables (Roblox says it is device specific and not reliable).
- Whether `ElevatorService` line 689 gate swing runs per server step during the drive.
- Whether sway (Camera+3) and shake (Camera+3) write the camera in a clashing order.
