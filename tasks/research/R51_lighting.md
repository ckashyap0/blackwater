# R51 research: lighting for BlackWater (2026-12-15)

Web research only. No project file changed. Official sources (create.roblox.com docs, Roblox staff DevForum posts) are marked **[official]**. Community posts are marked **[community]**. Anything I could not confirm is marked **[UNCONFIRMED]**.

Project context I read (read-only): `Config/RuntimeLighting.luau` sets legacy fog (`FogStart=2, FogEnd=95, FogColor 38,46,47`), Ambient 33,35,32, ExposureCompensation .18, EnvironmentSpecularScale .1, ShadowSoftness .5, a ColorCorrection grade and a Bloom (Threshold 1.5). `Utilities/MobilePerf.luau` detects phones with `TouchEnabled and not KeyboardEnabled`, turns off shadows on lights with Range 18 or less, and halves particles.

---

## 1. Facts: how Roblox lighting behaves per device

### 1.1 Lighting technology is now "Unified Lighting" (2025)
- `Lighting.Technology` is deprecated. Two Studio-only properties replace it: `LightingStyle` (Realistic / Soft) and `PrioritizeLightingQuality`. Studio beta 2025-01-21, fully live 2025-07-23. Old Future maps to Realistic + PrioritizeLightingQuality Enabled. ShadowMap maps to Soft + Enabled. Voxel maps to Soft + Disabled. **[official]** https://devforum.roblox.com/t/let-there-be-unified-light-unified-lighting-is-fully-live/3401512
- Neither property is scriptable, "similar to the old Technology property". You cannot switch lighting style per device from Luau. **[official]** same URL. The Light sources doc also says LightingStyle is "modifiable only in the Properties window". https://create.roblox.com/docs/effects/light-sources
- `PrioritizeLightingQuality = true` "prioritizes features such as advanced shadows and high-quality shaders at closer distances"; false prioritizes view distance. "If lighting and shadows are very important to the artistic feel of your game, set this to true." **[official]** https://create.roblox.com/docs/environment/lighting
- Realistic + PrioritizeLightingQuality Disabled = "Future" with a shorter shading distance, so the switch to lower-detail lighting happens closer to the player. **[official]** Unified Lighting FAQ (URL above).
- `ShadowSoftness` works only under Realistic. **[official]** https://create.roblox.com/docs/environment/lighting
- Roblox de-prioritized the "GPU Light Grid" shown at RDC 2023. **[official]** Unified Lighting FAQ.

### 1.2 Quality levels and what drops
- Roblox does not publish a per-level feature table. The QualityLevel enum page says the effects of each level "are platform- and device- specific and can not be relied upon". It also says low levels may disable some post effects completely and skip far objects. **[official]** https://create.roblox.com/docs/reference/engine/enums/QualityLevel.md
- Shadows: "The Roblox engine automatically degrades shadow quality as client graphics quality level decreases, eventually disabling shadows altogether at quality levels below 4." **[official]** https://create.roblox.com/docs/performance-optimization/improve . **[UNCONFIRMED]** whether "4" means the player's 1 to 10 slider or the internal 1 to 21 QualityLevel scale.
- Future on Android: fully rolled out 2024-10-29 as a Client Beta. Staff reply (LightBeamRays, 2024-10-30): Future shows "if you are running at Graphics Quality level 4/10 and up", and "we disable Future automatically if your device can't run it at least at 30 FPS". **[official]** https://devforum.roblox.com/t/future-is-bright-on-android-is-fully-rolled-out-client-beta/3235808 and `?page=4`. Devices without Future fell back to ShadowMap during the rollout. https://devforum.roblox.com/t/progressive-rollout-of-future-lighting-on-android-devices-client-beta/3064250
- iOS: I found no official statement of the iOS threshold. **[UNCONFIRMED]**
- "Per-pixel lighting distance depends on the current quality level." **[official]** https://devforum.roblox.com/t/future-is-bright-phase-3-released/878634
- Light update frequency per frame drops at lower quality levels (reply attributed to a Roblox engineer). **[UNCONFIRMED staff status]** https://devforum.roblox.com/t/lighting-delayed-if-moving-a-lot-in-low-graphics/2839000
- Low-end Android draw-distance floor: the design doc says the draw distance is at least 500 studs even at the lowest level. RDC26 (2026-09-11) announced the raise from 200 to 500 at QL1 for Late 2026. **[official]** https://create.roblox.com/docs/performance-optimization/design , https://devforum.roblox.com/t/rdc26-what-we-announced/4865880

### 1.3 Shadow-casting light limits and costs
- "The number of per-pixel lights as well as number of shadowed lights is limited in each particular frame." No number is published. **[official]** Phase 3 post (URL above).
- A community member says the engine handles about 16 shadow-casting lights on screen at once. Above that, lights swap in and out and pop or flicker. The thread is from Jan 2026 and shows PrioritizeLightingQuality enabled. **[community, UNCONFIRMED number]** https://devforum.roblox.com/t/please-fix-roblox-lighting-flicker-prioritizelightingquality-is-enabled/4239728
- Cost order (staff): "Spot shadows are the cheapest (if their angle is reasonably narrow, say below 120 degrees)", then Surface, and "the most expensive (by a margin) are point shadows". Surface light shadows are limited by light size and shadow map resolution. **[official]** Phase 3 post.
- "Point lights can be more performance intensive on low-end devices than other local light sources." **[official]** https://create.roblox.com/docs/tutorials/use-case-tutorials/lighting/enhance-indoor-environments
- Shadow map caching (reply dated 2026-01-26 by TigerRabbit2, staff status not shown): "if any object moves inside the shadow volume, then that part of the shadow map needs to be regenerated". A point light renders 6 cube faces, so one part can add several draw calls. Updates get throttled by how much of the light is on screen. Caching is automatic, with "no manual control". The reporter saw shadow draw calls spike into the thousands when dynamic objects move under lights (about 1,500 in Doors). **[UNCONFIRMED staff]** https://devforum.roblox.com/t/shadow-draw-calls-are-broken/4045934
- Official mitigations: disable `CastShadow` on small parts, disable shadows on moving objects, turn `Light.Shadows` off where not needed, "Limit the range and angle of light instances", and disable lights "on a room-by-room basis for indoor environments". **[official]** https://create.roblox.com/docs/performance-optimization/improve

### 1.4 Light range
- The local light range limit doubled from 60 to 120 studs on 2025-09-23. The post says "computational cost rises exponentially" with range, but one 120-stud light can replace four 60-stud lights. **[official]** https://devforum.roblox.com/t/extended-light-ranges-doubling-the-limit-to-120/3954367
- "Brightness is still limited to the light's defined range." **[official]** https://create.roblox.com/docs/effects/light-sources
- Roblox promised improved attenuation ("enhanced falloff control") "in the next couple of months" in Sep 2025. I found no release post. **[UNCONFIRMED shipped]**

### 1.5 Lighting gotchas that hit phones
- A scrolling Texture (offset changed every frame) invalidates the light grid. One iPhone 6s report measured 4 to 8 ms of lighting work per frame. Staff shipped a partial mitigation in April 2025 and said the full fix was still pending. **[official staff replies]** https://devforum.roblox.com/t/scrolling-a-texture-instance-invalidates-lightgrid-causing-massive-cpu-cost-on-mobile/3056701
- Legacy fog on Apple mobile: one report (June 2025, iPhone 12 and iPad) says `FogColor/FogStart/FogEnd` drew pitch-black patches that Android and PC did not show. Reverting the fog fixed it. **[community]** https://devforum.roblox.com/t/lighting-issues-on-apple-mobile-devices/3682732 . **BlackWater uses legacy fog. Test on an iPhone.**
- Depth of field appears disabled on the Android client (single report, July 2025). **[community, UNCONFIRMED]** https://devforum.roblox.com/t/is-depth-of-field-broken-on-the-latest-roblox-clientplayer/3795595

### 1.6 New rendering features, 2024 to 2026
| Date | Feature | Notes | Source |
|---|---|---|---|
| Sep/Oct 2024 | `ColorGradingEffect` with `TonemapperPreset` Default / Retro | Works with any lighting tech; Compatibility lighting removed | https://devforum.roblox.com/t/compatibility-lighting-becomes-retro-tone-mapping-sunset-migration/3128560 , https://create.roblox.com/docs/environment/post-processing-effects |
| Jul 2025 | Unified Lighting | See 1.1 | above |
| Sep 2025 | Light range 120 | See 1.4 | above |
| Feb 12 2026 | Emissive masks: `EmissiveMaskContent`, `EmissiveStrength`, `EmissiveTint` on SurfaceAppearance, MaterialVariant, TerrainDetail | Glows and blooms "like the Neon material"; "does not currently act as a dynamic light source"; Strength and Tint scriptable at runtime; mask uses the red channel only | https://devforum.roblox.com/t/emissive-masks-are-now-live-for-published-experiences/4357705 |
| 2026 (Spring roadmap, May 8) | 4K textures, texture streaming, mesh streaming + improved LODs (opt-in), SLIM v1 | Shipped | https://devforum.roblox.com/t/creator-roadmap-2026-spring-update/4625473 |
| Jul 2026 | Scene Analysis tool | Triangle and draw-call counts per pass, including a **Shadows** pass; `SceneAnalysisService:GetTriangleCompositionAsync` (exposed through MCP) | https://create.roblox.com/docs/performance-optimization/scene-analysis , https://devforum.roblox.com/t/full-release-scene-analysis-tool/4620678 |
| Late 2026 | QL1 draw distance 500 on low-end Android | Announced at RDC26 | https://devforum.roblox.com/t/rdc26-what-we-announced/4865880 |
| Mid 2027 | PBR material response improvements, material layering | Announced, not shipped | RDC26 URL |
| none | Screen-space reflections for parts, global illumination | Feature requests only; no roadmap item found | https://devforum.roblox.com/t/screen-space-reflections-for-baseparts/2265174 |

Atmosphere: I found no 2024 to 2026 change. The doc covers Density, Offset, Color, Decay, Glare, Haze and `StartDistance`, and says it "doesn't affect the legacy FogStart fog". It says nothing on indoor use or cost. https://create.roblox.com/docs/environment/atmosphere

---

## 2. Facts: techniques for realistic interiors

### 2.1 Official Creator Hub tutorial: "Enhance indoor environments with realistic lighting"
https://create.roblox.com/docs/tutorials/use-case-tutorials/lighting/enhance-indoor-environments (cabin sample) **[official]**
- LightingStyle Realistic. Surround indoor spaces with Parts "with a thickness of at least 1 stud" (the sample uses 2.5) so the engine detects them as indoors and outdoor light does not leak in.
- `EnvironmentDiffuseScale` and `EnvironmentSpecularScale` = 1 so metal reflects properly.
- Ambient warmed to 83,70,57. ExposureCompensation 0.5 instead of raising Brightness. ColorCorrection Contrast .05, Saturation .1. Atmosphere Density .5.
- Lights: desk lamp SpotLight Face Bottom, Angle 140, Brightness 4, Range 12, Shadows on, plus a separate fill PointLight Range 12 in a tinted colour (142,157,125). Candle group: one PointLight per group (Brightness .7, Shadows on), not one per flame. Radio glow: SurfaceLight Range 4, Brightness 2.
- "Use only as many point lights as the lighting requires."
- Related official tutorial: https://create.roblox.com/docs/tutorials/3D-art/enhancing-outdoor-environments-with-future-lighting (outdoor; I did not read it).

### 2.2 Community practice (horror and realistic builds)
- Realism comes from darkness around the lit pools, normal maps and roughness: "Materials, roughness specifically, play a huge role." Matte surfaces catch light well. (Jan 2026) **[community]** https://devforum.roblox.com/t/help-how-do-these-people-get-such-good-lighting/4309608
- Faking bounce or GI with many extra lights works but can be "inefficient" because each light adds specular highlights and cost. **[community]** https://devforum.roblox.com/t/custom-global-illumination-and-you-should-consider-adding-this-in-your-builds/3019344
- AO baked into the diffuse/colour map in Blender, matched to the in-game lighting. **[community, older]** https://devforum.roblox.com/t/roblox-and-normal-maps-a-guide-to-baking-and-hacks-for-3d-modeling/370063
- Flashlights: a moving shadowed SpotLight rebuilds its shadows every frame. Users report big FPS drops, and turning off the flashlight's shadows fixed artifacts. Set `CastShadow=false` on the flashlight's own parts. **[community]** https://devforum.roblox.com/t/spotlight-drops-fps-dramatically-up-to-90-fps-drops/2827679 , https://devforum.roblox.com/t/fib-v3-player-owned-spotlight-often-casting-broken-shadows/879219
- Neon vs emissive: emissive masks behave like Neon (glow + bloom) and do not light the room. Neon's own doc page says nothing on this. That Neon lights nothing is common knowledge, not documented. **[UNCONFIRMED in docs]**
- I found no published lighting breakdown from a major Roblox horror game (Doors, Pressure and others). **[UNCONFIRMED]**

---

## 3. Facts: measuring performance on phones

- **MicroProfiler** **[official]** https://create.roblox.com/docs/studio/microprofiler
  - Phone: turn on MicroProfiler in the in-game Settings menu, then open the shown `IP:port` (e.g. `:1338`) in a browser on a PC on the same network. Add `/90` for 90 frames. Use "Save to file" to keep the dump.
  - PC/Studio: Ctrl+F6 (in game Ctrl+Alt+F6 also works per the docs).
  - "Generally, the mobile client is the best place to profile your game."
  - Blue frame = render-bound. Red = render-bound with GPU wait over 2.5 ms. Orange = scripts/physics.
  - Lighting tags: `Perform/Scene/computeLightingPerform` (light grid + shadow updates), `LightGridCPU`, `ShadowMapSystem`, `Perform/Scene/RenderView` (render + post). https://create.roblox.com/docs/performance-optimization/improve
- **Frame targets**: 16.67 ms = 60 FPS, 33.33 ms = 30 FPS. Consistent frame times matter, not just the average. **[official]** MicroProfiler and https://create.roblox.com/docs/performance-optimization/design
- **Draw calls**: Render stats under Shift+F2 (Ctrl+Shift+F2 on desktop shows FPS and draw calls). Official example budget for a baseline device: under 1,000 draw calls and 1,000,000 triangles (an example from one game, not a rule). **[official]** design doc, https://create.roblox.com/docs/videos/hardware-testing-guide . A community guide suggests 500 draw calls and 500k triangles in view. **[community]** https://devforum.roblox.com/t/real-world-building-and-scripting-optimization-for-roblox/3127146
- **Memory**: Developer Console (F9 or /console) Memory tab: `PlaceMemory > GraphicsTexture`, `GraphicsMeshParts`, `Sounds`. On phones, Settings > Performance Stats shows FPS, memory and ping. Roblox publishes no MB budget. Low-end phones "have severe memory limitations" and crash on out-of-memory. **[official]** https://create.roblox.com/docs/performance-optimization/identify , https://create.roblox.com/docs/performance-optimization/test-on-hardware
- **Player hardware** **[official]** (test-on-hardware page): Android is about 65% of a typical game's players. About 60% of those have 2 to 4 GB RAM and 35% have 4 to 8 GB. Over half score 10k to 20k on Passmark. Example test phones: Infinix Smart 9, Moto G05, Oppo A18, Fire HD 10 (2023), Galaxy S22 Ultra. Run 10 to 15 minute sessions to catch thermal throttling. The Studio device emulator "isn't accurate for memory usage" or frame rate.
- **Live data**: the Creator Dashboard Performance page charts client FPS, memory and crash rate. Investigate if crash rate rises above 2 to 3%. **[official]** identify page.
- **Scene Analysis** (Studio, during play): Triangle composition shows Shadows-pass draw calls. Its numbers "don't necessarily match what players see on their devices". **[official]** scene-analysis page.

### Device class detection in Luau
- `UserSettings():GetService("UserGameSettings").SavedQualityLevel` is readable (wrap in pcall). It returns `Automatic` for players on auto, and the effective level is not exposed. `GraphicsQualityLevel` is Roblox Script Security (unreadable). **[official]** https://create.roblox.com/docs/reference/engine/classes/UserGameSettings , https://create.roblox.com/docs/reference/engine/enums/SavedQualitySetting.md ; community confirms Automatic hides the real level: https://devforum.roblox.com/t/how-to-detect-what-automatic-has-set-graphics-quality-to/1614362
- Roblox advises: "Avoid changing visual effects in scripts based on UserGameSettings.SavedQualityLevel. Doing so makes it harder for the engine's automatic scaling to work." **[official]** design doc.
- `UserInputService.PreferredInput` (Touch / KeyboardAndMouse / Gamepad), full release 2025-10-14. Roblox recommends it over `TouchEnabled` for UI decisions. A planned change makes `TouchEnabled` true on any device with a touch surface (Windows touch laptops, handheld PCs). **[official]** https://devforum.roblox.com/t/full-release-introducing-preferredinput-and-improved-touch-capabilities/3750890
- `GuiService.ViewportDisplaySize` (Small / Medium / Large by physical size), full release 2025-10-21. Staff say it "should not be used to make decisions about rendering quality". **[official]** https://devforum.roblox.com/t/full-release-build-cross-platform-ui-with-the-viewportdisplaysize-api/3880384
- So no official API gives "device power". The workable signal is measured frame time on the client, plus a player-facing option. (Inference from the facts above.)

---

## 4. Recommended lighting spec for BlackWater

These are recommendations, not facts. Each one rests on the facts above. Owner decisions are flagged.

### 4.1 Global settings (Studio, both places where relevant)
- Keep **LightingStyle Realistic**. Set **PrioritizeLightingQuality = true**: interiors have short sightlines, so shadows matter more than view distance (1.1). Check the current value in Studio, since Future migrated to Enabled automatically.
- Seal every room with collision/shell parts at least 1 stud thick (2.5 is safer) so Realistic treats it as indoors (2.1). Floors are underground, so this mainly stops yard/sky leaks at the shaft and lift doors.
- Keep Ambient dark-neutral (current 33,35,32 is fine). Lift the look with ExposureCompensation (currently .18; try .3 to .5) rather than Brightness, as the tutorial does.
- EnvironmentSpecularScale: try .3 to .5 (currently .1) so wet steel and enamel catch practical lights. Watch for sky-coloured reflections (BlackWater Gotchas already note sky reflectance on dark parts). Test in Play, not Edit.
- Fog: **A/B test legacy fog against an Atmosphere** on an iPhone before release, because of the iOS black-patch report (1.5). **[UNCONFIRMED]** how Atmosphere reads indoors underground; test it.
- Post: keep the ColorCorrection grade and Bloom (Threshold 1.5 so only tubes, emissives and Neon bloom). Use DepthOfField only during camera cuts (Android may ignore it). SunRays only in the surface yard. Optional: `ColorGradingEffect` TonemapperPreset Default, compared side by side with the current grade.

### 4.2 Per-room light recipe
Budget per visible view on PC: **at most 4 shadowed lights visible, 8 in total within range**. That stays well under the per-frame cap (about 16 per a community report). Unshadowed lights are cheaper but still cost range.

| Room type | Key (shadowed) | Fill / bounce (never shadowed) | Emissive / glow | Notes |
|---|---|---|---|---|
| Corridor with fluorescent battens | One SpotLight per 2 to 3 battens: Face Bottom, Angle 100 to 120, Range 16 to 22, Shadows on | One SurfaceLight on each batten diffuser, Angle 90 to 120, Range 10 to 14, Shadows off (gives the long lit strip) | Tube: Neon or an emissive mask on the fixture mesh; bloom does the glow | Narrow spots are the cheapest shadows (1.3). Never use shadowed PointLights here |
| Control room (Room 1 type) | 1 to 2 SpotLights over the desks/panels, Shadows on | One low PointLight or upward SpotLight (Face Top, Angle 160 to 180) at floor level under the main pool, Brightness .2 to .4, colour sampled from the floor, Shadows off: lights the ceiling like floor bounce | Meter faces, indicator lamps: emissive masks (light nothing, cost little) | Fixes the "dark ceiling" look without global ambient |
| Large hall (pump, filter, chamber) | 2 to 4 high SpotLights (Range 40 to 80 now that 120 is allowed), Shadows on | 1 to 2 wide SpotLights aimed at walls, Shadows off, as bounce | Practical lamp heads emissive | One long-range light can replace four short ones (1.4); fewer lights win |
| Work lamp / task area | The work lamp SpotLight, Shadows on (it is the story light) | One small PointLight on the lamp head, Range 4 to 6, Shadows off, for the halo | Bulb emissive | Matches the cabin desk lamp recipe (SpotLight + fill) |
| Stair / shaft / ladder | One SpotLight per landing, Shadows on only if a player is likely to stand in it | None | Exit and sign plates emissive | Lights in shafts see moving lifts: see moving parts rule below |
| Flooded / black water areas | Shadowed light only above the water, not under it | Low SpotLight skimming the surface, Shadows off | none | Do not scroll the Ripple texture every frame (light grid cost on phones, 1.5). Check whether anything animates it |
| Surface yard (outdoor) | Sun/moon (global shadows) + 2 to 3 shadowed yard floodlights | Unshadowed wall washes | Window and lamp emissives | Atmosphere + SunRays only here |

Rules for every room:
1. **Moving parts**: any light whose volume holds a moving part (fans, scraper bridges, lift cars, swinging lamps, chains, doors mid-animation) must have Shadows off, or the moving part gets `CastShadow=false`. Moving parts force shadow-map rebuilds (1.3).
2. **Flicker effects**: animate Brightness on unshadowed lights only. **[UNCONFIRMED]** whether Brightness changes rebuild shadow maps; measure it.
3. **Room culling**: on the client, set `Enabled=false` for lights in rooms the player is not in or next to (official advice, 1.3). The floors are linear, so room adjacency is easy to tag.
4. **Contact shadows / AO**: bake AO into the Blender colour maps (already the project's texture route) at the wall/floor joint, under props, behind pipes. That is free at run time and works at every quality level, including those where the engine drops shadows.
5. **Flashlight**: the local player's flashlight is a SpotLight, Angle 45 to 60, Range 40 to 60, Shadows on, with `CastShadow=false` on the viewmodel and torch. Each client sets **Shadows off on other players' flashlights**. That keeps 1 moving shadowed light per screen, not 4. (Inference; no source covers multiplayer flashlights.)

### 4.3 Device tier table
Tier choice runs on the client: start from `PreferredInput` (Touch → T2, else T1). Step down one tier if the median frame time over 10 s stays above 30 ms (below about 33 FPS). Step back up only after 30 s under 20 ms. Add a player setting, "Lighting: High / Medium / Low", that overrides the tier. Do not read `SavedQualityLevel` (Roblox advises against it). Below all of this, the engine itself drops shadows at quality levels below 4 and turns Future off on Android below 30 FPS.

| Feature | T1 PC / console | T2 phone / tablet | T3 low (auto step-down or player "Low") |
|---|---|---|---|
| Hero shadowed SpotLights | On, max 4 visible | On, max 2 visible (nearest to camera in the current room) | Off |
| Minor lights (Range 18 or less) shadows | On | Off (MobilePerf already does this) | Off |
| Shadowed PointLights | None anywhere (swap to SpotLights) | None | None |
| Fill / bounce lights | On | On | Keep 1 per room, rest `Enabled=false` |
| Lights in non-adjacent rooms | Disabled | Disabled | Disabled |
| Own flashlight shadows | On | On | Off |
| Other players' flashlight shadows | Off | Off | Off |
| Particles | 100% | 50% (current) | 25% |
| Bloom | On | On | Off **[UNCONFIRMED cost; measure]** |
| ColorCorrection grade | On | On | On (part of the look) |
| DepthOfField | Cutscenes only | Off | Off |
| Scrolling / animated textures | On | Static | Static |
| Emissive masks / Neon | On | On | On |
| Fog / Atmosphere | On | On | On (test iOS separately) |

Change to MobilePerf: switch the phone test to `UserInputService.PreferredInput == Enum.PreferredInput.Touch`, and listen for its change signal (1.6, 3). The current `TouchEnabled and not KeyboardEnabled` check still works on touch laptops (they report a keyboard). It misses tablets with a keyboard attached.

### 4.4 Measurements to take (before and after the lighting pass)
Devices: the owner's PC, one 2 to 4 GB Android phone, one iPhone (owner to name the models). Studio numbers do not count, because Studio skews performance stats.

Per floor (F5, F4, F3, plus the yard), at 3 fixed camera spots (busiest room, longest corridor, set piece with moving parts):
1. MicroProfiler 90-frame dump on each device: median and p95 frame ms, `computeLightingPerform` ms, `ShadowMapSystem` ms, `RenderView` ms.
2. Render stats (Shift+F2 / Ctrl+Shift+F2): total draw calls. Scene Analysis Triangle composition in a Studio playtest: Shadows-pass draw calls and triangles.
3. Count of shadowed lights within range and in view at each spot (Studio-only helper behind `RunService:IsStudio()`).
4. Dev Console Memory: total, GraphicsTexture, GraphicsMeshParts. On the phone: the Performance Stats overlay.
5. Graphics levels 1, 4, 8, 10 plus Automatic on each phone: screenshot each one, and confirm lights still read (no full-bright fallback, no black patches).
6. 15-minute thermal run on the Android phone: FPS at minute 1 against minute 15.
7. After release: Creator Dashboard client FPS, memory and crash rate per device (investigate if crash rate rises above 2 to 3%).

Pass targets (proposed): PC p95 at or under 16.7 ms. Phones median at or under 33 ms (30 FPS) and p95 at or under 40 ms on Automatic. Total draw calls under 1,000 on the baseline phone (the official example). No light popping when sweeping the camera in any room. Memory flat across a full run (no growth from floor to floor).

### 4.5 Open questions [UNCONFIRMED]
- Whether "quality levels below 4" (shadows off) uses the 1 to 10 slider or the 1 to 21 internal scale.
- The real per-frame cap on shadowed lights (community says about 16) and whether it is lower on mobile.
- iOS Future threshold and fallback.
- Whether Brightness or Color tweens on a shadowed light force shadow rebuilds.
- Whether the improved attenuation from Sep 2025 has shipped.
- Atmosphere behaviour and cost in a sealed underground space, and whether it suppresses legacy fog.
