# R52 research summary: shaders, smooth motion, FPS (2026-12-17)

Detail files: `R52_shaders.md`, `R52_motion.md`, `R52_performance.md`. The code audit below lives only here.
Nothing changed in Studio or in scripts. All findings are research and read-only audit.

## Why movement feels laggy (code audit, ranked)
Paths under `places/game/src/` unless marked `lobby\`.

1. **Sprint and crouch go through the server.** `MovementController.luau:28-34,81-88` sends intent; `CharacterService.luau:242-276` sets WalkSpeed on a 0.1 s loop (`:302`), only after the server sees speed > 0.75 (`:262`). Speed snaps 12 to 18 one round trip plus up to 100 ms late. FOV and bob wait on the same `EHSprinting` attribute. All three agents flagged this as the top cause.
2. **No acceleration or deceleration.** Starts and stops are instant.
3. **Full-screen BlurEffect as motion blur.** `ImmersionController.luau:10,97-105,144`: up to 2.4 on turns, 1.0 the whole sprint, driven by noisy per-frame look delta. Reads as dropped frames.
4. **Shake restore fights bob removal.** `SetPieceFX.luau:181-195` restores an absolute pre-bob CFrame while `WalkEffect.luau:73-79,161` also strips the bob. Aim drifts during shakes while walking. Several RenderStep bindings share priorities +2/+3/+4, so order is not fixed.
5. **Mouse roll is frame-rate dependent.** `SwayEffect.client.luau:42-45` uses raw per-frame mouse delta (clamp 7.5 px). Near nothing at 144 fps, clamped at 30 fps.
6. **Too much stacked view motion while sprinting.** `WalkEffect.luau:26-40` bob .14, sway .13, roll 1.1 deg, limp, step jitter, plus FOV 70 to 76, blur, mouse roll. `ImmersionConfig.luau:3-5` values are unused. Mop bob runs its own 1.3 Hz clock (`HeldSway.luau:222,234`).
7. **Stock third-person animation.** No custom AnimationIds. Crouch is procedural legs over default walk (`CrouchPoseController.luau:93-100`); remote crouch depth is unsmoothed raycast per Stepped (`:39-45,68-72`). Remote flashlight arm is rigid (`EquipmentController.luau:717-747`).
8. **Marty idle is linear.** `MartyNPC.luau:68-80` ignores keyframe EasingStyle; `:284` loops with a pop; saccades twitch.
9. **Server-animated mechanisms.** `Level5Floor.luau:74-106,237-383` server tweens (lever, key, needle, valve). `MartyFloor4.luau:907-939` moves the caught body from the server per frame. Cranks follow replicated progress in 1% steps (`InteractionService.luau:153-157`, `StepHold.luau:51`).
10. **Cutscene camera hitch.** `Cinematic.luau:151`, `GateCut.luau:72` use raw `GetServerTimeNow`; `MechanismController.luau:271-279` already has the smoothed clock to reuse.
11. **Lobby UI uses Back easing and scale on hover** (`lobby\...\LobbyPolish.client.luau:13,29`, `ShopController.luau` pops). Breaks the house rule.
12. **Per-frame waste:** `CameraController.luau:90` scans the character every frame; `SetPieceFX.luau:164-169`, `MechanismController.luau:338`, `ScreenFade.luau:351`, `SetPieceController.luau:121,223` loop descendants or tags per frame.

Already good: exp-decay smoothing nearly everywhere, dt clamps, crouch spring with 120 Hz substeps, client-side doors and gates on a smoothed clock, reduced-motion options, auto lighting tiers.

## Shaders (no custom shaders on Roblox; the look comes from light design)
Top moves, settings in `R52_shaders.md` section (c):
1. Warm pools (about 255,196,140) against cool fog and lower ambient (about 22,24,24), exposure up to .35 to .5. One hero pool per room.
2. Dark neutral Skybox, then EnvironmentSpecularScale .4 to .6 so PBR materials read. Wet patches at roughness .35 to .5.
3. Fake lit air: dust particles in lamp pools plus crossed Beam cones that fade near the camera. [UNCLEAR] whether particles take local light; test in a scratch place first.
4. Emissive lamp masks (strength 2 to 4), bloom Size 28 to 36, Threshold near 1.5.
5. Fog: legacy fog or Atmosphere, never both. A/B on a phone.
6. Per-floor colour grade, colder and more washed out going down.
7. Screen layer: weak vignette, 6 to 8 Blender grain tiles cycling at 18 to 24 fps around .92 transparency, with a toggle. Grain hides banding.
8. Grime only where water, hands and heat would leave it.
9. Light events: sodium warm-up, fluoro flicker-on, blackout to emergency red.
10. Every addition goes into `LightingTiersController` tiers and gets a phone test.
Not shippable yet: Studio Beta particle features, Early Access wet coat and AO maps. `Atmosphere.StartDistance` status [UNCLEAR].

## Smooth motion
- Motion blur verdict: Roblox has none. A uniform blur reads as lag. Remove the sprint blur; drop the turn blur or cap it at Size 1 to 1.5 above about 200 deg/s. Ryan asked for "a TAD bit" on Nov 29, so owner call.
- Speed ramps: 0.15 s start, 0.1 s stop, 0.35 s walk to sprint.
- One footfall clock for footstep sound, camera bob and held items.
- Small landing dip, sprint start and hard stop cues.
- Camera motion and FOV sliders.
- Custom third-person walk, run and crouch animations with matched foot speed.
- Traps: never smooth raw mouse input, don't add Tarkov-style heavy inertia, never drive the camera from Heartbeat or tweens.

## FPS and lag
- Measure on a real client first: Shift+F5, Shift+F2 draw calls, MicroProfiler (Ctrl+F6), F9 Script Profiler, Studio fake ping (Alt+S).
- Biggest render cost: shadowed lights. PointLight shadows cost most, narrow SpotLights least. Current cap (6 PC, 2 phone) is reasonable; turn hero lamps into narrow SpotLights, cut light Range, cull far rooms.
- CastShadow off on invisible `R46Collider` parts and small props. Occlusion culling is on by default but skips transparent parts. SLIM (Dec 2025) is the new LOD tool.
- Roblox advises against keying effects off SavedQualityLevel (most players read Automatic). Keep the device plus frame-time tiers already in `LightingTiersController` and extend them to particles, post effects and loop rates.
- `MobilePerf` scales only particle rate today.

## Recommended order
1. Client-predicted sprint and crouch with server validation, plus speed ramps (needs security review and an automatic Codex server review).
2. Remove the blur, fix shake restore to relative, give each RenderStep binding its own priority, per-second mouse roll, trim the sprint motion stack.
3. Move Level 5 tweens, cranks and the F4 caught body to the client; smoothed clock in Cinematic and GateCut.
4. MicroProfiler pass per floor; shadow and light-range audit.
5. Shader pass on one room (Room 1 F2): light contrast, Skybox plus specular, dust and beams, emissive and bloom, grain and vignette.
6. Custom character animations; Marty keyframe easing; lobby easing fix.
