# R52 research: "impressive shaders" for BlackWater (2026-12-17)

Web research only. No Studio change, no other repo file changed. Builds on `tasks/research/R51_lighting.md` (light costs, device tiers, Unified Lighting, emissive masks, light range 120, shadow budgets). I do not repeat those facts here.

Current values I read (read-only) in `places/game/src/ReplicatedStorage/Game/Shared/Config/RuntimeLighting.luau`: Ambient 33,35,32, OutdoorAmbient 24,27,23, ExposureCompensation .18, EnvironmentDiffuseScale .32, EnvironmentSpecularScale .1, ShadowSoftness .5, legacy fog 2 to 95 studs in 38,46,47, grade `BlackwaterGrade` (Brightness .015, Contrast .18, Saturation -.16, Tint 239,243,236), `FixtureBloom` (Intensity .2, Size 22, Threshold 1.5). `LightingTiersController` already runs T1 to T3 and turns the fixture bloom off on T3. `SurvivalController` already has a `DownedVignette`.

Source tags: **[official]** = create.roblox.com docs or Roblox staff posts. **[community]** = DevForum users, press, reviews. **[UNCLEAR]** = I could not confirm it.

The short answer first: Roblox has no custom shaders, so "impressive shaders" in BlackWater has to come from five places: light design (contrast and colour of the practical lights), material response (roughness and specular), fake volumetrics (beams and lit particles), a screen layer (grade, bloom, vignette, grain), and moments where the light changes. Most of what makes the praised games look good is art direction, not tech.

---

## (a) What the praised games do

| Game | What makes it look good | Art direction or tech? | Source |
|---|---|---|---|
| Alien: Isolation (2014) | Post effects copy late-1970s film stock: chromatic aberration "like a camera lens", film grain, lens flare, depth of field, motion blur. The grain has a player slider in the options. Deferred renderer chosen so steam and many dynamic corridor lights light the particles, which gives a volumetric feel. Contact-hardening shadows, SSAO. The team calls audio and lighting the "two power things" in horror, and says making metal behave in very dark scenes is "a tricky balance". | Both. The 1970s film look is art direction carried by post effects. Lit steam is tech. | https://www.pcgamer.com/alien-isolation-is-still-a-terrifying-audiovisual-masterpiece , https://www.engadget.com/2014-10-07-alien-isolation-launch-interview.html , https://www.dsogaming.com/news/alien-isolations-engine-supports-up-to-a-million-particles-via-computer-shaders/ , https://www.pcgameshardware.de/Alien-Isolation-Spiel-2938/Specials/Technik-Infos-und-True-Audio-Support-1133499/ , https://www.techradar.com/gaming/creative-assembly-says-alien-isolation-2s-custom-tech-enabled-a-realistic-atmosphere-unreal-engine-5-couldnt-we-felt-that-a-custom-solution-would-give-us-that-perfect-frame-response-that-you-want-in-that-kind-of-really-really-dark-environment |
| INSIDE / LIMBO (Playdead) | Simple shapes, muted colours and a restrained palette, then local shadowed volumetrics and careful fog. Dithering stops colour banding from ruining dark gradients ("Banding in Games" talk). The VFX talk is titled "Turn it Down 90%": restraint is the method. An unofficial transcript says they cap fog intensity so bright lights still punch through [UNCLEAR]. | Mostly art direction (palette, restraint, composition). Dithering and volumetrics are tech. | https://blog.playdead.com/articles/inside_presentations/inside_publications.html , https://gdcvault.com/play/1023002/contactUs , https://80.lv/articles/the-rendering-of-inside-low-complexity-high-fidelity |
| Control (Remedy) | Brutalist concrete, bare walls, formations of fluorescent ceiling light. The team dropped clutter (water stains, cables, pipes) on purpose, and leaned on lighting artists to "give it all life". Calm mundane spaces make the chaos read. Ray traced reflections and contact shadows on PC. | Art direction first (form, materials, light shapes). RT is extra. | https://gamedeveloper.com/design/how-remedy-harnessed-the-ethereal-beauty-of-brutalism-to-shape-i-control-i- , https://www.adobe.com/products/substance3d/magazine/control-how-one-senior-environment-artist-created-entire-brutalist-material-library , https://techradar.com/news/how-remedy-and-nvidia-teamed-up-to-push-pc-gaming-to-its-limits-with-control |
| Half-Life: Alyx | Baked indirect light (lightmaps and probes), trim sheets, careful art direction. Light flicker patterns reused from Quake. | Mostly art direction plus baked bounce. | https://developer.valvesoftware.com/wiki/Source_2/Docs/Level_Design/Lighting , https://pcgamer.com/half-life-alyxs-lights-flicker-just-like-they-did-in-quake-almost-25-years-later |
| Amnesia: The Bunker | Light is the mechanic: a fuelled generator powers the bunker lights, and blackouts plunge the player into pitch dark with a more active monster. Reviewers credit grime plus minimal light and shadow for the look. | Art and game design. | https://store.epicgames.com/en-US/news/amnesia-the-bunker-is-a-chilling-underground-obstacle-course-of-horror , https://www.gamesradar.com/amnesia-the-bunker-generator , https://gamingbolt.com/amnesia-the-bunker-review-and-then-the-darkness |
| Signalis | Low-poly models and pixel textures with a CRT-style filter on top, but modern lighting and colour work underneath. Reviewers single out the lighting and camera work. | Art direction (limited palette, strong graphic shapes) plus a screen filter. | https://indiegraze.com/?p=989 , https://www.gamesradar.com/uk/exploring-the-resurgence-of-the-low-fi-3d-visual-style-of-the-ps1-era/ |
| Lethal Company | Renders at a low internal resolution, then edge detection, posterization, volumetric fog (also used for gameplay), bloom, depth of field and a modelled helmet visor. Mostly stock Unity HDRP effects. | Tech choices that read as a style. Not reproducible on Roblox (no render resolution control, no full-screen shader). | https://80.lv/articles/how-to-achieve-lethal-company-s-graphics-with-unity-hdrp |
| Iron Lung | Tiny, low-poly, low-fidelity space. The outside world only appears as grainy low-res photos. Fear comes from limited information, not detail. | Pure art and game design. | https://bloody-disgusting.com/video-games/3707036/iron-lung-review/ |
| Left 4 Dead (Valve) | Light picks out key buildings and points the way. Simple exponential fog separates enemies from backgrounds and cuts visual noise. | Art direction. | https://www.patreon.com/GameDesignerNotes/posts/left-4-dead-161836386 , https://bloody-disgusting.com/news/3227846/horror-declassified-a-look-at-lighting-in-horror-games/ |
| SOMA, Content Warning | I found no usable technical breakdown in the time I had. [UNCLEAR] | | |

### Roblox titles
- **DOORS**: the volumetric light in its final room uses no plugin (not Volumika). Community guesses: particles or beams with a camera-distance fade. No LSPLASH breakdown exists. **[community]** https://devforum.roblox.com/t/how-to-make-volumetric-light-like-in-the-last-room-from-the-game-doors/3139990
- **Pressure, The Mimic, Apeirophobia, Blackhawk Rescue Mission, Dead Rails**: I found no published lighting or post breakdown. Roundups praise atmosphere only in general terms; one recommends playing at graphics 8 or higher. **[UNCLEAR]** https://www.endsights.com/best-horror-games/ , https://progameguides.com/roblox/best-roblox-horror-games/
- **Frontlines** and other Roblox fidelity showcases (July 2026 Roblox interviews): reflective materials, 4K textures, emission maps ("leveled up the visuals ... tenfold"), custom terrain variants, set dressing done inside Studio. **[official]** https://about.roblox.com/newsroom/2026/07/roblox-studio-fidelity-creator-interviews-twin-atlas-fluorlite-maximillian-ecos

### What the games share (my synthesis)
1. **A few strong light sources and real darkness between them.** Darkness reads as dark only next to light. Every praised game has high local contrast, not a low overall exposure.
2. **Light colour carries the period.** Alien uses a period film look. 1970s industrial practicals were sodium (orange), mercury (blue-green) and warm tungsten, with cool fluorescent tubes. A warm/cool split between practical pools and fog/ambient gives depth for free.
3. **Lit air.** Steam, dust and haze lit by the lamps (Alien, INSIDE, Lethal Company). This is the single most "expensive looking" cue.
4. **Restraint in post.** Grain, CA and bloom sit just above notice. Playdead's "turn it down 90%" sums it up.
5. **Materials that respond.** Wet, scuffed, rough-varied surfaces that throw a highlight back toward the camera. Bare walls are fine if the light on them is good (Control).
6. **Light that changes.** Flicker, blackout, emergency light, generator failure. A light change is a set piece the player remembers.

---

## (b) Roblox capability map, December 2026

No custom shaders, no LUTs, no full-screen custom post, no render resolution control. A July 2026 request thread for lens flare, volume scatter, chromatic aberration, LUT presets and custom effects has no staff reply. **[community]** https://devforum.roblox.com/t/more-lighting-effects/4755018 , https://devforum.roblox.com/t/lut-color-grading-effects/2608807

### Live and usable now
| Feature | What it does for us | Cost and notes | Source |
|---|---|---|---|
| Lighting `ExposureCompensation` | Range -5 to 5. Lift or drop the whole frame without flattening the contrast that Ambient would flatten. | Free. | **[official]** https://create.roblox.com/docs/reference/engine/classes/Lighting.md |
| `EnvironmentSpecularScale` | "Make smooth objects reflect the environment ... especially important to make metal look more realistic." The environment is the Sky. | Free. It mirrors the Skybox, so underground a bright sky gives blue reflections (already in Gotchas). Fix: a dark neutral Sky. | **[official]** same |
| `EnvironmentDiffuseScale` | Sky-based ambient fill. | Free. Raises shadows evenly, so keep it low underground. | **[official]** same |
| `ShadowSoftness` | Realistic style only. | Free. | R51 |
| Legacy fog (`FogStart/End/Color`) | Our current fog. | "Fog properties are hidden when Lighting contains an Atmosphere object", so you choose one or the other. iOS black-patch report (R51). | **[official]** Lighting.md |
| `Atmosphere` | Density, Offset, Color, Decay, Glare, Haze. New `StartDistance` (Dec 9, 2026) keeps the near field clear: "values in the low hundreds" outdoors, "no performance cost". A commenter says it may still sit behind a flag [UNCLEAR live]. Glare and Decay need Haze above 0 and work around the sun, so they do nothing underground. | Cheap. High Density darkens the whole scene (community). | **[official]** https://create.roblox.com/docs/environment/atmosphere , https://devforum.roblox.com/t/atmosphere-fog-can-now-start-away-from-the-camera/5025106/1 ; **[community]** https://devforum.roblox.com/t/horror-game-lighting/1086876 |
| `ColorCorrectionEffect` | Brightness, Contrast, Saturation, TintColor. The only colour grade. Several can stack (we already stack per-hazard grades). | Cheap. No split toning, no curves. TintColor multiplies, so it can only remove light. | **[official]** https://create.roblox.com/docs/environment/post-processing-effects.md |
| `ColorGradingEffect` | `TonemapperPreset` Default (post-2019, vivid, contrasty) or Retro (pre-2019, less saturation and contrast). Nothing else. | Cheap. | **[official]** same, https://create.roblox.com/docs/reference/engine/classes/ColorGradingEffect.md |
| `BloomEffect` | Glow on pixels above Threshold. With emissive masks and Neon, this is our "glow shader". | Moderate full-screen cost. T3 already turns it off. | **[official]** post-processing page |
| `DepthOfFieldEffect` | Cutscenes. | Reported off on Android (R51). | R51 |
| `SunRaysEffect` | Sun only. Useless underground. | | **[official]** |
| `BlurEffect` | Whole-screen blur (menus, concussion). | | **[official]** |
| SurfaceAppearance PBR + emissive masks | Colour, normal, roughness, metalness maps. Emissive mask, `EmissiveStrength`, `EmissiveTint` (live Feb 2026, runtime scriptable). Emissive glows and blooms but does not light the room. | Texture memory. Local lights affect SurfaceAppearance only under Future/Realistic (community). | R51, **[community]** https://devforum.roblox.com/t/surfaceappearance-studio-beta/663449?page=14 |
| MaterialVariant | Tiled PBR per base material. AlphaMode support (Studio Beta Feb 2026, adds Opaque). | | **[official]** https://devforum.roblox.com/t/studio-beta-introducing-alpha-mode-to-materialvariant/4406303 |
| Decals / Textures | Grime layers: drips, stains, wet patches, rust bleed. | Cheap. Do not scroll a Texture every frame (light grid cost on phones, R51). | R51 |
| Beams | Fake light shafts and haze sheets. In Future lighting, beams are not lit by local lights (open bug since Sep 2023), so you bake brightness into Color, Transparency and `LightEmission`. | Cheap per beam. Edges show at grazing angles: fade by distance to the beam line on the client (v3 method). | **[community]** https://devforum.roblox.com/t/light-influence-doesnt-work-on-beams-in-future/2593734 , https://devforum.roblox.com/t/fake-volumetric-lighting-w-beams-proximity-transparency/2845337 |
| ParticleEmitter | Dust motes, steam, mist. Users report that `LightInfluence` on particles does respond to local lights in Future, so dust shows only inside lamp pools: a cheap "lit air" effect. | Overdraw cost from large soft particles over the screen. Halve on phones (already done). | **[community]** same thread (2593734) [UNCLEAR, test it] |
| ScreenGui overlays | Vignette, grain, lens dirt, damage. Draws over the 3D view. | Very cheap if static. Full-screen transparent images still add fill cost on weak phones [UNCLEAR how much]. Mind the notch insets. | **[community]** https://devforum.roblox.com/t/grainy-image-filter/1866620 , https://devforum.roblox.com/t/vignette-post-process/2952893 |
| EditableImage | Generate grain frames at run time. A community module pools about 20 frames and cycles them. | Memory per image. No measured numbers. Pre-made noise tiles do the same job without EditableImage. | **[community]** https://devforum.roblox.com/t/film-grain-effect-using-editable-images/3608786 |
| UI drop shadows, per-corner UICorner | HUD polish only. | | **[official]** https://devforum.roblox.com/t/studio-beta-new-ui-capabilities-shadows-individual-corners/4636263 |

### In beta or Early Access (cannot ship yet)
| Feature | What it adds | Blocker | Source |
|---|---|---|---|
| ParticleEmitter Detail texture, Warp, `AlphaErosion` (Studio Beta, Dec 4 2026) | Scrolling detail inside smoke, heat-shimmer style warp, dissolve-out. Exactly what steam and drain mist need. | "You can't publish games with new particle effects" during the beta; published games show plain particles. | **[official]** https://devforum.roblox.com/t/studio-beta-particleemitter-secondary-detail-texture-warp-and-alpha-erosion-effects/5016333 |
| SurfaceAppearance `Roughness`, `RoughnessScale`, `Metalness`, `MetalnessScale`, `SpecularWeight`, Coat (`CoatWeight`, `CoatRoughness`, `CoatColor`, `CoatDarkening`, `CoatFlattenNormal`), `OcclusionMapContent`, `OcclusionStrength`, `MicroOcclusionStrength` (Early Access, Dec 2026) | Coat = a wet or varnished layer on top (wet floors, enamel, lacquered panels). Occlusion map = baked AO for indirect light only. | EA program only. No Team Create, no Save to Roblox. Coat: Windows/Mac at higher quality. Occlusion: desktop medium and up, not on mobile. | **[official]** https://devforum.roblox.com/t/early-access-build-richer-more-believable-materials-coat-occlusion-and-new-surface-controls/5027583 |
| `Lighting.AmbientOcclusionIntensity` (0 to 1, default 1) | Scales the engine's own screen-space AO. At 0 the engine skips it. "Negligible cost." | Same EA program. It implies the engine already runs SSAO at default 1 [UNCLEAR on which quality levels]. | same |
| UIBlur (Studio Beta, Dec 2026) | Backdrop blur behind a GuiObject (3D world included). Presets Light/Medium/Heavy, max 10 active. | Cannot publish live games with it during beta. | **[official]** https://devforum.roblox.com/t/studio-beta-uiblur/5025072 |
| Terrain SDF, virtual texturing, projected decals (EA) | Not relevant indoors. | EA. | **[official]** https://devforum.roblox.com/t/weekly-recap-december-7-december-11-2026/5027988 |

### Not possible on Roblox
Real volumetric fog (no native support, called hardware heavy), real chromatic aberration on the 3D view, LUTs, split toning, posterization, low internal resolution, screen-space reflections, custom AO. Re-rendering the world through a ViewportFrame to fake these doubles the draw cost and loses lighting parity (ViewportFrames show no reflections and Neon washes to white, per Gotchas). **[community]** https://devforum.roblox.com/t/volumetric-lighting-fog-implementation/3164737

---

## (c) Top 10 recommendations for BlackWater, ranked

Ranked by visible gain per hour, cheapest first where equal. Every number is a starting point to tune in Play mode (Edit mode lighting lies). Test each floor at graphics 4, 8 and 10.

### 1. Re-light for contrast and a warm/cool split (art direction, free)
- Practical pools warm, everything else cool. Tungsten work lamps and bulkheads: `Color` 255,196,140 (about 3000 K). Old fluorescent tubes: 230,240,225 (slightly green). Sodium yard and hall lamps: 255,170,90. Emergency: 255,60,40.
- Push Ambient down and lights up, so pools hold their shape. Try Ambient 22,24,24 and OutdoorAmbient 16,18,18 (cool neutral, less green than now), and raise ExposureCompensation from .18 to .35 to .5 to win the brightness back on lit surfaces. The owner said "too dark" in Oct, so judge it with the pools brighter, not the room darker.
- Leave the floor and walls under each pool brighter than anything around them, and give every room one "hero" pool that points the way (Left 4 Dead rule). The objective target sits in or next to it.
- Why first: every praised game above wins here, and it costs nothing at run time.

### 2. Make materials answer the light (Blender maps + two Lighting values)
- Add a dark neutral Skybox for the Game place underground (all six faces about 20,20,22, slight vertical gradient). Then raise `EnvironmentSpecularScale` from .1 to .4 to .6 so steel, enamel and wet concrete throw highlights without sky-blue tints. Keep `EnvironmentDiffuseScale` at .2 to .32.
- In the Blender texture batches: roughness maps with real variation (0.35 to 0.5 on wet floor patches, drip trails and worn handrails; 0.8 to 0.95 on dry concrete and painted block). This is the "realism comes from roughness" advice in R51, and the reason a lit wet floor looks expensive.
- Bake AO into colour maps at wall/floor joints, under props and behind pipes (already the pipeline). Keep that up until Occlusion maps leave Early Access.
- When Coat ships live: `CoatWeight` .3 to .6, `CoatRoughness` .05 to .15 on wet floors and enamel panels. Do not plan on it yet (EA, no Team Create).

### 3. Lit air in every hero pool (particles first, beams second)
- **Dust motes**: one ParticleEmitter per hero pool, inside the light cone. Texture: a soft round Blender sprite (`Config.FX.Textures`). `LightInfluence` 1, `LightEmission` 0, `Brightness` 1, `Rate` 3 to 6, `Lifetime` 8 to 14, `Size` .05 to .12, `Speed` .05 to .2, `SpreadAngle` 180, `Drag` 2, `Transparency` sequence 1 to .4 to 1, `Acceleration` 0,-.02,0. If local lights do light particles (test first), motes appear only inside the pool and vanish in the dark. That is the effect.
- **Haze sheets / light cones**: under the hero SpotLights only. Two crossed Beams from the lamp head to the floor, `FaceCamera` false, `Width0` .3 to .6 (lamp lens), `Width1` 4 to 7 (pool size), `Texture` a soft vertical gradient with feathered sides, `LightEmission` .6 to 1, `LightInfluence` 0 (it does nothing in Future anyway), `Color` the lamp colour, `Transparency` .9 at the top to 1 at the floor. Fade with the v3 proximity script (distance from camera to the beam line, `MaxDistance` 40, `MinDistance` 4), driven from a CollectionService tag and only for beams within 60 studs.
- **Steam and mist**: large soft particles, `LightInfluence` 1, `Transparency` .85 to .95, `Size` 4 to 8, `Rate` 1 to 3, near valves and drains. Upgrade with `DetailEnabled` and `AlphaErosion` once the particle beta ships live.
- Tiers: T1 all, T2 half rate and no beams beyond the current room, T3 motes off, beams off. Add these names to `LightingTiersController`.

### 4. Emissive accents with tuned bloom
- Every practical fixture gets an emissive mask on its lens or tube: `EmissiveStrength` 2 to 4 for tubes and bulbs, 1 to 2 for meter backlights and indicator lamps, `EmissiveTint` matching the light's Color. The fixture itself is then the brightest thing in frame, so the light reads as coming from it.
- Bloom: keep `Threshold` near 1.5 (only emissives and Neon cross it), raise `Size` from 22 to 28 to 36 for a softer halo, keep `Intensity` .2 to .35. Look at it beside a tube in a dark corridor: the halo should be noticeable only when you look for it.
- Animate `EmissiveStrength` along with the light's Brightness in flicker beats, so the tube and its light die together (SetPieceFX.Lamp already toggles EmissiveStrength).

### 5. Fog that makes depth, not murk
- Option A (keep legacy fog): FogStart 6 to 10 (not 2, so the near field stays crisp), FogEnd 70 to 110 per floor, FogColor darker than now (26,30,32), so far rooms sink into black-green rather than grey.
- Option B (Atmosphere, per floor from `AtmosphereController`): `Density` .3 to .45, `Offset` 0, `Haze` 0, `Glare` 0, `Color` 30,34,36, `Decay` 30,34,36, `StartDistance` 8 to 15 if the property is live.
- Choose by A/B test on an iPhone (black-patch report against legacy fog, R51). Do not run both: an Atmosphere hides the legacy fog.
- Big halls (pump hall, filter hall) get the thickest fog so the far wall becomes a silhouette against its lamps (INSIDE style). Small rooms get the thinnest.

### 6. A per-floor colour grade that tells the descent
- `ColorCorrectionEffect` only (no LUTs). Keep the base `BlackwaterGrade` and set per-floor values from the floor's runtime attribute:
  - Yard / Floor 5: Contrast .14, Saturation -.10, Tint 245,240,232 (warm, almost normal).
  - Floor 4: Contrast .18, Saturation -.16, Tint 239,243,236 (current).
  - Floor 3: Contrast .20, Saturation -.22, Tint 232,240,236.
  - Floors 2 and 1: Contrast .24, Saturation -.30, Tint 226,236,234 (cold, drained).
- Tween between grades during the lift ride (2 to 3 s, Quart), so the player feels the world draining without a cut.
- A/B `ColorGradingEffect` `TonemapperPreset` Retro against Default for a "1970s film" feel. Retro lowers contrast and saturation, so the grade may need Contrast raised .05 to compensate. Owner call.

### 7. A screen layer: vignette and film grain (cheap, all tiers)
- **Vignette**: one full-screen ImageLabel (Blender-made radial alpha, 1024 px, black, corners at about .55 opacity, clear centre two-thirds). `ScreenGui.ScreenInsets` set to None (or `IgnoreGuiInset` true) so no gap appears around notches. `ImageTransparency` .15 to .3. Keep it below the HUD in `DisplayOrder`. Reuse the `DownedVignette` idea but always on and much weaker.
- **Grain**: 6 to 8 pre-made 256 px grey-noise tiles exported from Blender (project rule: textures from Blender), uploaded as one batch, `ScaleType` Tile, `TileSize` 256 px, `ImageTransparency` .9 to .94, swapped at 18 to 24 fps on `RenderStepped` with a random tile offset each frame. Grain hides banding in the dark gradients under the pools (Playdead's reason) and gives the 1970s film feel (Alien's reason). This needs no EditableImage.
- Add a player setting "Film grain: On / Off" like Alien: Isolation. Default On.
- Skip fake chromatic aberration. A UI overlay cannot shift the 3D image, and coloured fringe images at the screen edges look cheap.

### 8. Grime layers that sell age (art direction)
- Decals or SurfaceAppearance overlays (AlphaMode Overlay or Transparency) for: rust bleed under every bolt line and flange, water streaks down walls under pipes and vents, tide marks at 0.3 to 0.6 studs up walls in wet rooms, dark wet floor patches round drains and pumps (low roughness), scuffed paint paths on floors along walking routes, soot above old lamps.
- Rule: grime goes where water, hands, feet and heat would put it. Random grime reads as noise (Control dropped clutter on purpose).
- One Blender grime atlas, imported as one batch, reused on every floor.

### 9. Light that changes (set pieces)
- Use the existing Beats Lights system for three signature light events per floor, drawn from what the praised games do:
  - **Sodium warm-up**: after a power restore, hall lamps start deep red-orange (255,80,30, Brightness .2) and climb to full amber over 15 to 30 s. Real sodium lamps behave this way, so it is period-true and unusual in Roblox games.
  - **Fluorescent strike**: tubes flicker 2 to 5 times with a tick sound before they hold. Use unshadowed lights for the flicker (R51 rule) and tie in `EmissiveStrength`.
  - **Brownout / blackout**: a whole room drops to emergency red with the dust motes still lit in the one remaining pool (Amnesia: The Bunker generator logic).
- These moments, not static settings, are what players clip and share.

### 10. Hold the line on cost and test the look on phones
- Every addition above belongs to a tier in `LightingTiersController`: grain, vignette, grade and emissives on all tiers; beams and motes T1/T2; bloom off on T3 (already).
- Check each floor with Scene Analysis and the MicroProfiler steps in R51 4.4 before and after. Overlay images, beams and big particles all add fill cost, mostly on phones.

---

## (d) Traps to avoid

1. **Darkening everything instead of contrasting.** Low exposure plus low ambient makes a grey murk. Make the pools brighter and let only the space between them be dark.
2. **Turning up post effects to look "cinematic".** Grain above about 10% visible, heavy vignette, bloom halos you notice at a glance: all read as cheap or as a phone filter. Playdead's "turn it down 90%" is the guide. Grain that is too strong also shimmers on HUD text, so keep it under the HUD.
3. **Raising EnvironmentSpecularScale with a bright sky.** Metal and wet floors turn sky-blue underground. Change the Sky first.
4. **Expecting beams to be lit by local lights.** In Future they are not (open bug). Bake the colour and brightness into the beam itself, and fade it near the camera or its edges show.
5. **Running Atmosphere and legacy fog together.** The Atmosphere hides the legacy fog. Pick one per place.
6. **High Atmosphere Density underground.** It darkens the whole scene rather than adding haze between lights.
7. **Shipping beta or EA features.** Particle Detail/Warp/AlphaErosion and UIBlur block publishing during their betas. Coat, Occlusion maps and `AmbientOcclusionIntensity` need the EA program, which disables Team Create and Save to Roblox. Plan for them; do not build on them in the live place.
8. **Using Glass, high Reflectance or Neon for water and glow.** Already in Gotchas: Glass renders milky and reflects the sky, Neon washes to white in ViewportFrames. Use emissive masks for glow and opaque murky Plastic for water.
9. **Scrolling Textures and per-frame loops over many instances.** Scrolling textures cost lighting work on phones (R51). Beam fade scripts should run over a tagged list near the player, not `workspace:GetDescendants()` each frame.
10. **Judging in Edit mode or at quality 10 only.** Edit lighting is far brighter than runtime, and phones drop shadows and effects at low quality. Judge in Play at 4, 8 and 10.
11. **Copying stylised looks Roblox cannot do.** Lethal Company's low-res posterized look, Signalis' CRT filter and real chromatic aberration need full-screen shaders. A half-fake version will look worse than a clean image.
12. **Random grime and clutter.** Grime must follow water, hands, feet and heat. Control shows bare surfaces work when the light is good.

---

## Open questions [UNCLEAR]
- Whether local lights light ParticleEmitters with `LightInfluence` 1 under Realistic lighting today (one user report). Test in a scratch place before building recommendation 3.
- Whether `Atmosphere.StartDistance` is live for everyone or still flagged.
- Which quality levels run the engine's own SSAO that `AmbientOcclusionIntensity` scales.
- Fill cost of one or two full-screen transparent ImageLabels on a 2 to 4 GB Android phone. Measure in the MicroProfiler.
- Whether `TonemapperPreset` Retro suits the look or just flattens it. Owner call after an A/B capture.
