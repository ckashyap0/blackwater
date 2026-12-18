# R52 research: movement feel, camera, motion blur (2026-12-17)

Builds on `tasks/research/R51_animation.md` (read that first: it covers NPC animation, Animation Graphs, joint upgrade, job objects, shake caps, cut rules). This file covers what R51 did not: how the player's own movement and camera feel, motion blur, frame pacing, and how other players look on your screen.

Web research plus a read-only look at the repo. No project file, Studio object or vault note changed. Markers: **[official]** = create.roblox.com or Roblox staff; **[community]** = DevForum users, press, blogs; **[UNCLEAR]** = not confirmed from a primary source or needs a test here.

---

## 0. What the code does today (read 2026-12-17)

Facts from the repo that explain "laggy and unpolished". Paths under `places/game/src/`.

1. **Sprint and crouch speed come from the server, as an instant step.** `ServerScriptService/GameServer/Services/CharacterService.luau` line 276 sets `h.WalkSpeed` every step from `Utilities/SprintModel.luau`, which returns `SprintSpeed` (18) or `WalkSpeed` (12) with no ramp. The client only sends an intent (`MovementController.luau`, re-sent every 0.5 s). So when a player presses Shift, nothing happens for one round trip (often 80 to 250 ms), then speed jumps 12 to 18 in one frame. Same for crouch (12 to 6) and release. This is the most likely cause of "moving feels laggy". [UNCLEAR: exact delay; measure with ping in a live server.]
2. **No acceleration or deceleration on the character.** No PlayerModule fork, no `Humanoid:Move` override, no `ControllerManager`. Roblox's default Humanoid reaches walk speed almost at once (a DevForum thread puts it at "999m/s^2") **[community]** https://devforum.roblox.com/t/make-walkspeed-acceleration-faster/2857467 . Starts and stops are instant, which reads as weightless.
3. **Motion blur is a uniform Gaussian `BlurEffect`.** `GameClient/Controllers/ImmersionController.luau` line 10: `MOTION_BLUR={.45,1.0,2.4}`. Blur Size = turn rate x 0.45 + **sprint x 1.0**, capped at 2.4, fast in, slow out. So the whole screen is soft the entire time you sprint, and it smears on every look. Gaussian blur has no direction, so it reads as out of focus or a dropped frame, not as motion. Reduced Motion and holding a job turn it off.
4. **Footstep sound and camera bob run on two clocks.** Bob footfalls come from `StarterCharacterScripts/WalkEffect.client.luau` (`steps` counter, `STEP = StepDistance` 5.8). Footstep sounds come from `ImmersionController._Audio` on Heartbeat with its own distance counter that resets to 0 when you stop. Same stride length, separate phase, so the thud and the dip can drift apart. [UNCLEAR how visible; log both footfall times in one walk.]
5. **No camera landing dip.** Drops play a landing thud (`ImmersionController` lines 39 to 48) but no camera code reacts to landing (grep of `WalkEffect`, `CameraController`: none).
6. **Good already:** every camera layer uses `1 - exp(-k*dt)` smoothing with `dt` clamped (WalkEffect, ImmersionController, CameraController). Camera work is in `BindToRenderStep` at `Camera+1` (CameraController), `Camera+2` (ImmersionController), `Camera+4` (WalkEffect), with WalkEffect removing its offset at `Camera-1` so aim never drifts. Mouse look is not smoothed. FOV ramps are mild (70 idle, 71.5 walk, 76 sprint, `MotionResponse` 9 = half-life about 0.077 s). Doors, gates and lift doors already animate on clients from server stamps (R51 1.3).

---

## (a) What praised games do

### Movement: response first, weight second
- **Fast to start, a little slower to stop, never sluggish.** Source/CS movement uses ground friction 4 (CS, CS:S) or 5.2 (CS:GO) and an acceleration value around 5.5; players reach speed in a fraction of a second. **[official, Valve wiki]** https://developer.valvesoftware.com/wiki/Sv_friction ; accelerate value **[community, conflicting 5.5 vs 5.6]** https://csdb.gg/commands/server/sv_accelerate
- **Weight overdone is the classic failure.** Escape from Tarkov's 0.12.12 inertia system (Dec 2021) slowed starts, stops and sprint turns on purpose; big streamers called it sluggish and it split the community. **[community]** https://www.dexerto.com/escape-from-tarkov/dr-disrespect-biggest-gripe-escape-from-tarkov-1746307/ , https://www.sportskeeda.com/esports/feels-like-dogs-t-summit1g-voices-opinion-adding-inertia-escape-tarkov . Lesson: weight belongs in the camera and sound, not in long input delays.
- **Titanfall 2:** a designer interview says the movement code stayed the same while the animation change made landings "feel more grounded". Animation and camera sell feel without touching control response. **[community]** https://www.gamedeveloper.com/design/designer-interview-getting-i-titanfall-i-s-controls-just-right
- **Character velocity as a spring.** Daniel Holden (Ubisoft La Forge, Epic): turn input into a desired velocity, run the actual velocity through a critically damped spring; the half-life trades response against smoothness. **[community, expert]** https://theorangeduck.com/page/spring-roll-call

### Camera: animate perception, not the head
- **Mirror's Edge (GDC, DICE):** parenting the camera to the mocap head jittered; aiming it at a point 15 m ahead felt dead. The rule they shipped: "animate the perception of a movement", tuned by hand, and they cut camera motion back after early builds caused motion sickness. Every landing has a matching landing animation; heavy landings differ from light ones; wall hits play a camera impact. **[community, slides]** https://www.slideshare.net/slideshow/creating-first-person-movement-for-mirrors-edge-3151885/3151885 , GDC Vault https://gdcvault.com/play/1012171/Creating-First-Person-Movement-for
- **Doors (Roblox):** community breakdowns credit the feel to an eye at head height (not above the root), bob tied to walk speed, slight tilt and overshoot from springs, and blur. **[community, not from LSPLASH]** https://devforum.roblox.com/t/how-would-i-go-about-making-a-smooth-custom-first-person-camera-system-like-doors/2200738 , https://devforum.roblox.com/t/how-to-make-a-realistic-1st-person-walk-script-like-doors/2051857 . One poster says they spring-damped raw mouse input; that adds input lag (see traps).
- **Alien: Isolation:** the camera sits higher than most shooters, which some players found odd. **[community]** https://www.pcgamer.com/au/the-making-of-horror-masterpiece-alien-isolation-it-was-a-giddy-exhausting-intense-time
- **Frictional (SOMA, Amnesia):** held objects lag behind the mouse, which sells weight (R51 2.8). Half-Life: Alyx uses an inertia system for object weight while keeping throws usable. **[community]** https://www.roadtovr.com/?p=94886
- **Game feel theory:** Steve Swink defines game feel as real-time control "emphasised by polish": control response comes first, polish second. GMTK's "Secrets of Game Feel and Juice" draws on "The Art of Screenshake" and "Juice it or Lose it". **[community]** https://en.wikipedia.org/wiki/Game_feel , https://kenney.nl/learn/must-see-videos-for-indie-developers
- Not found in this pass: primary sources on Outlast, Amnesia: The Bunker, Doom Eternal, Ready or Not, Lethal Company, Frontlines, Deepwoken, Blackhawk Rescue Mission, Pressure. Claims about those games are left out. [UNCLEAR]

### Shared pattern across the praised games
1. Input reaches the screen at once. Mouse look is never smoothed.
2. Speed changes ramp over 0.1 to 0.3 s, not 0 and not 1 s.
3. The camera adds a few small layers on top (bob scaled by speed, a dip on landing and on each footfall, a slight roll into strafes and turns, FOV a few degrees wider at speed), and each layer eases with a spring or exponential decay.
4. Every motion has a sound on the same frame (footfall, landing, cloth on sprint start).
5. Players can turn the extra layers down (XAG 117 below).

### Easing (why some motion looks tacky)
- Linear starts and stops have infinite acceleration at the ends: they read as machines or as lag catching up.
- Back, Elastic and Bounce look like cartoons; they also overshoot with no mass behind it. R51 3.2 already bans them.
- Use exponential decay or a critically damped spring for anything that follows a moving target; a fixed-time curve (Quart, smootherstep) for one-shot moves with a known end. A spring keeps velocity when the target changes mid-move; a tween restarts from zero velocity and kinks.

---

## (b) Motion blur verdict

### Facts
- **Roblox has no native motion blur.** The post-processing page lists six effects: Bloom, Blur, ColorCorrection, DepthOfField, SunRays, ColorGrading. No motion blur, and `BlurEffect` is a Gaussian blur over the whole 3D view. **[official]** https://create.roblox.com/docs/environment/post-processing-effects . No 2025 or 2026 announcement found. One third-party guide claims a game-settings motion blur toggle exists. [UNCLEAR, not in Roblox docs; treat as false]
- **Fake methods on Roblox:** scale `BlurEffect.Size` by camera turn rate per frame **[community]** https://devforum.roblox.com/t/camera-motion-blur-script/1666079 , https://devforum.roblox.com/t/potential-changes-to-my-motion-blur/447065 . Forum users point out the limit: real camera blur is directional and stronger on far objects; Roblox can't do that. **[community]** https://devforum.roblox.com/t/motion-blur-effect/102658 , https://devforum.roblox.com/t/blureffectdirection-vector2/52082
- **Camera vs per-object blur:** camera blur smears the whole frame when you turn (the type most players hate); per-object blur smears only fast things. Players who keep any blur keep light per-object blur. **[community]** https://us.ktcplay.com/blogs/technology-hub/motion-blur-on-vs-off-gaming , https://tech4gamers.com/gamers-ditch-motion-blur-dof/ . PC Gamer (Aug 2026) argues it should no longer be on by default. **[community]** https://www.pcgamer.com/games/we-havent-needed-motion-blur-in-games-for-a-long-time-so-i-wish-it-would-stop-being-the-default/
- **Why games use it at all:** to hide judder at 30 fps. At 60 fps and up, the display already blurs motion through persistence, so extra blur only removes detail. [community consensus, same sources]
- **Accessibility:** Xbox XAG 117 says avoid camera shake, bob and motion blur or let players turn them off, and give FOV and head-bob sliders (Halo Infinite: blur 0 to 100%; ESO: head-bob slider; Cyberpunk: "additive camera motions"). **[official, Microsoft]** https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117

### Verdict for BlackWater
- Our blur is the worst kind: camera-wide, non-directional, and on during the whole sprint. Players read a soft screen during fast motion as low frame rate. It likely adds to "laggy". **Recommendation: remove the sprint term, and turn the turn term down or off.** Ryan asked for "a TAD bit" (Nov 29), so this is an owner call.
- If the owner keeps some: turn term only, starts above about 200 degrees per second, peaks at Size 1 to 1.5 (not 2.4), half-life in about 0.03 s and out about 0.08 s, off with Reduced Motion, plus a player toggle. Never during walking, never during sprint alone.
- Better tools for speed and panic, all on Roblox today: FOV +4 to 6 on sprint (already there), a faint vignette darkening on sprint or fear (ColorCorrection or a UI gradient), breath and cloth sound, slightly stronger bob. `DepthOfFieldEffect` pulses suit scare moments and cuts (focus snaps to Marty), not movement.

---

## (c) Roblox techniques with code-level guidance

### c1. Frame-rate independent smoothing
- Exponential decay (Rory Driscoll 2016): `a = lerp(a, b, 1 - exp(-lambda*dt))`; with half-life `h`, `lambda = ln2 / h`. **[community, canonical]** https://www.rorydriscoll.com/2016/03/07/frame-rate-independent-damping-using-lerp/ . Freya Holmer's talk "Lerp smoothing is broken" covers the same. Holden's form: `lerp(x, g, 1 - 2^(-dt/h))`. https://theorangeduck.com/page/spring-roll-call
- Our code uses rate `k` in `1 - exp(-k*dt)`: half-life = 0.693 / k. k 6 = 0.12 s, k 9 = 0.077 s, k 15 = 0.046 s, k 22 = 0.032 s.
- Clamp `dt` to 1/30 s or 0.1 s (we do), and clamp the weight to [0,1].
- A plain `x += (t-x)*0.1` per frame is frame-rate dependent: at 144 fps it moves more than twice as fast as at 60. Every hit on `* 0.1`, `:Lerp(t, .2)` style code in camera or prop scripts is a bug. [grep for fixed-alpha lerps is worthwhile; not done here]

### c2. Critically damped spring (for anything that needs velocity)
Exact form, Holden, half-life parameter, Luau-ready:
```lua
-- x, v: state; g: goal; h: half-life in seconds
local function spring(x, v, g, h, dt)
	local y = (2 * 0.69314718) / math.max(h, 1e-5) -- d/2 with d = 4 ln2 / h
	local j0 = x - g
	local j1 = v + j0 * y
	local e = math.exp(-y * dt)
	return e * (j0 + j1 * dt) + g, e * (v - j1 * y * dt)
end
```
Works on numbers or Vector3. For a slight overshoot (held flashlight, crouch settle), use an under-damped spring with damping ratio 0.6 to 0.8 (Quenty `Spring`: `Damper` < 1 bounces, 1 is critical, `Speed` = angular frequency) **[community]** https://quenty.github.io/NevermoreEngine/api/Spring , Fraktality `spr` (damping ratio + frequency) https://github.com/Fraktality/spr . Quenty's spring is solved exactly, so it is safe at large `dt`; a semi-implicit Euler spring is not.

Recommended values for BlackWater:
| Layer | Type | Value |
|---|---|---|
| Mouse look | none | raw, never smoothed |
| Eye position follow (vents, stairs) | exp decay | half-life 0.03 to 0.05 s (k 14 to 22) |
| Bob/sway amplitude blend (walk, sprint, idle) | exp decay | 0.08 to 0.14 s (k 5 to 9); we use 5 to 8, fine |
| FOV | exp decay | 0.08 to 0.15 s; we use 0.077 s, fine |
| Crouch height | spring | half-life 0.06 to 0.1 s, critical; CameraController uses `CrouchSpring=13`, fine |
| Landing dip | spring, kicked | velocity kick, ratio 0.7, frequency 8 to 12 rad/s |
| Flashlight lag behind view | spring | ratio 0.7 to 0.85, frequency 12 to 18 rad/s, max lag 2 to 3 degrees |
| Hand-worked props (valve, lever) | spring | ratio 0.7 to 1.0, frequency 10 to 18 rad/s (R51 P1) |
| Character velocity (accel ramp) | exp decay or spring | see c4 |

### c3. Camera update order
- `Enum.RenderPriority`: First 0, Input 100, Camera 200, Character 300, Last 2000 **[official]** https://create.roblox.com/docs/reference/engine/enums/RenderPriority . The RunService page's own sample calls `RenderStepped:Connect` "Also works, but not recommended" next to `BindToRenderStep` **[official]** https://create.roblox.com/docs/reference/engine/classes/RunService
- Camera writes belong in `BindToRenderStep` just after `Camera` (201 to 210), which we do. Heartbeat runs after the frame's simulation and can land after the frame is drawn, so a Heartbeat camera is a frame late and stutters. **[community, many threads]** https://devforum.roblox.com/t/jittery-lerp-camera-using-bindtorenderstep/2061158 , https://devforum.roblox.com/t/camera-cframelerp-jitter/4061838
- Joint `.Transform` writes go in `PreSimulation` (R51 2.2). Audio and anything that must run while minimised stays on Heartbeat (we do).
- Never TweenService the camera per frame or chain tweens on it; a new tween drops the old one's velocity. Tweens are fine for one-shot UI fades.

### c4. Adding acceleration to a Humanoid
Options, lightest first:
1. **WalkSpeed ramp on the client.** Each frame, `current = lerp(current, target, 1 - exp(-k*dt))`, write `h.WalkSpeed = current`. Gives sprint and crouch ramps. Does not give deceleration on release, because releasing the keys sets `MoveDirection` to zero and the Humanoid stops at once.
2. **Retained move vector (deceleration too).** The default ControlModule calls `Humanoid:Move` every frame at `RenderPriority.Input`. A tutorial forks PlayerModule and multiplies the move vector by a 0..1 `speedRatio` that ramps up over `accelTime` and down over `decelTime`, keeping the last direction while stopping **[community]** https://devforum.roblox.com/t/creating-heavy-character-movement-beginner-tutorial-acceleration-and-deceleration/3157702 (it uses 0.5 s accel as a visible demo; too slow for us). Without a fork, a binding at `Input+1` that calls `h:Move(retained*ratio)` may override it. [UNCLEAR, test]
3. **ControllerManager + GroundController** has `AccelerationTime` and `DecelerationTime` (docs sample: 0.2 and 0.4). **[official]** https://create.roblox.com/docs/characters/character-controller-library/controllers . Users report both depend on frame rate and diagonal input picks the wrong one. **[community]** https://devforum.roblox.com/t/improve-groundcontrollerdecelerationtimes-behavior/2835054 . It replaces Humanoid physics: too big a change for this project now.

Numbers for a grounded horror crew (designer judgment, test by feel): walk start 0.12 to 0.18 s to 90% speed; stop 0.08 to 0.12 s; walk to sprint 0.3 to 0.45 s; sprint to walk 0.25 s; crouch 0.15 s. Above 0.25 s on start, players call it sluggish (Tarkov trap).

### c5. Server vs client speed (the lag fix)
- The client owns its character's physics, so a server-written `WalkSpeed` is not real security: an exploiter can move fast anyway. Real protection is a server check on actual root velocity. Let the client set its own `WalkSpeed` (instant response, ramped as in c4) from the same `SprintModel` running locally, with stamina as the server's truth.
- Server keeps: stamina, exhaustion, `EHSprinting` for other players, movement locks (lift, intro, downed), and a speed check (horizontal speed over `SprintSpeed * modifier * 1.15` for 1 s = correct or flag). Server stops writing `WalkSpeed` in normal play and writes it only for hard locks.
- This touches movement, a security surface: CLAUDE.md requires pairing with `roblox-networking` + `roblox-security` and a Codex server review. Floor modifiers (slow zones, slips) must reach the client as attributes.

### c6. How other players look
- Remote characters are interpolated from network updates; the delay depends on distance, ping and settings **[community]** https://devforum.roblox.com/t/character-interpolation-period/1523855 . A third-party library says defaults replicate at about 20 Hz with a fixed interpolation delay **[community, UNCLEAR]** https://devforum.roblox.com/t/chrono-drop-in-custom-physics-replication-library/3873294 . Roblox's "Next Generation Replication" rollout was rolled back on 2026-05-05 and is in beta **[official]** https://devforum.roblox.com/t/heads-up-upcoming-rollout-of-improved-physics-replication/4618365
- Low frame rate on the owning client makes its character jitter for everyone (updates under about 15 fps starve interpolation) **[community]** https://devforum.roblox.com/t/position-replication-of-models-under-network-ownership-of-other-clients-is-sometimes-very-laggy/3845255 . Never flip a character's network owner back and forth (snaps). Setting a remote character's CFrame directly skips interpolation and jitters.
- Server Authority (full release July 2026) adds client prediction and rollback; BlackWater runs `AuthorityMode = Automatic` (R51 1.6), so it does not apply. **[official]** https://create.roblox.com/docs/projects/server-authority
- Default R15 `Animate` blends walk and run by speed (run weight grows toward 16) and scales playback by speed; tracks play at Core priority **[community + official enum]** https://devforum.roblox.com/t/runwalk-not-blending-in-roblox-rigs-based-on-walkspeed-like-in-player-characters/3814471 , https://create.roblox.com/docs/reference/engine/enums/AnimationPriority . At our 12 walk and 18 sprint, check crewmates for foot slide and a walk that looks like a jog. The instant 12 to 18 step also pops the blend; a ramp fixes both.
- AnimationTrack fades: `Play(fadeTime=0.1, weight, speed)` (R51 2.3). For locomotion swaps use 0.2 to 0.3 s; for reactions 0.05 to 0.1 s; for idle variants 0.4 to 0.6 s. Priority order high to low: Action4..Action, Movement, Idle, Core.

### c7. Frame pacing
- An even 60 fps feels smoother than a ragged 80; frame-time spikes are what players feel as stutter **[community]** https://www.howtogeek.com/889449/how-bad-frame-pacing-can-make-games-feel-awful/ , https://www.pcworld.com/article/2685112/forget-fps-heres-why-frame-time-is-the-pc-gaming-stat-that-matters-most.html . NVIDIA research also studies varying frame timing in first-person play **[official, NVIDIA]** https://research.nvidia.com/publication/2024-07_smoothly-varying-frame-timing-first-person-gaming.md
- On Roblox, hitches come from Luau spikes (big loops in one frame), streaming, `Instance.new` bursts, and GC. Find them with the MicroProfiler (Ctrl+F6) on a mid phone, not the averages. A spring or `exp` smoother hides a hitch in the follow but cannot hide a hitch in input.

---

## (d) Top 10 recommendations for BlackWater, ranked

1. **Client-predicted sprint and crouch speed** (c5). Biggest "laggy" fix. Client runs `SprintModel` and writes `WalkSpeed`; server owns stamina, locks and a velocity check. Files: `MovementController`, `CharacterService`, `SprintModel`. Needs security review.
2. **Speed ramps** (c4): start 0.15 s, stop 0.1 s, walk to sprint 0.35 s, crouch 0.15 s, frame-rate independent. Ship with item 1.
3. **Remove sprint motion blur and cut turn blur** to Size 1 to 1.5, threshold about 200 degrees per second, or off by default; owner call (b).
4. **One footfall clock**: WalkEffect emits the footfall (integer crossing of `steps`), the local player's footstep sound plays on it; other players keep the distance counter. Sound and dip land on the same frame.
5. **Landing dip**: on landing from a fall over about 1 stud, kick a spring down 0.08 to 0.2 studs (scaled by fall speed) with 0.5 to 1 degree pitch, ratio 0.7, settle 0.3 s; reuse the existing thud. Honour Reduced Motion.
6. **Start and stop cues**: on sprint start, FOV ramp already; add a short cloth or breath sound and a 0.3 degree forward pitch over 0.15 s; on hard stop, a 0.04 stud forward settle. Small, under the R51 caps.
7. **Fixed-alpha lerp audit**: grep camera, prop and NPC scripts for lerps with constant alpha or `+=` without `dt`; convert to `1 - exp(-k*dt)`. Test at 30, 60 and 144 fps.
8. **Crewmate locomotion check** (c6): 2 to 4 clients at 30 fps; check foot slide at 6, 12 and 18 studs/s; tune `Animate` walk/run speeds or move to a work-crew graph (R51 P3).
9. **Motion settings**: one "Camera motion" slider (bob, sway, roll, shake, blur together) plus the existing Reduced Motion; FOV slider 65 to 85. XAG 117.
10. **Frame-time budget pass**: MicroProfiler on phone emulator and a mid PC on each floor; fix any frame over 25 ms during movement. Stable 60 beats unstable 80.

---

## (e) Traps

- **Smoothing mouse look.** Adds 30 to 50% of the window as latency **[community, Photon docs]** https://doc.photonengine.com/fusion/current/addons/advanced-kcc/input-smoothing . Spring the additive layers, never the aim. (The Doors forum tip to damp mouse input is this trap.)
- **Too much weight.** Starts slower than about 0.25 s feel sluggish (Tarkov). Heavy feel goes in camera and sound.
- **Fixed-alpha lerp** (`:Lerp(t, .15)` per frame): speed depends on frame rate.
- **Camera on Heartbeat or in a TweenService tween**: late or kinked frames.
- **Server-side tweens and server-written motion**: replicated property streams look choppy; animate on clients from stamps (R51).
- **Gaussian "motion blur"**: reads as low fps; worst when tied to speed instead of turning.
- **Server-owned speed changes**: every speed change arrives one ping late.
- **Bob not tied to real speed**: bob while blocked by a wall, or bob that keeps going after a stop. Drive bob from planar velocity (WalkEffect does), and the footfall from the same clock as the sound.
- **Overlapping shakes**: two effects writing camera offsets in one frame add up past the caps (R51 P5: one shake budget).
- **Back, Elastic, Bounce easing; linear starts and stops** (a).
- **Shake or roll during play above the R51 caps**; horizon roll outside cuts.
- **Flipping network ownership** of characters, or setting a remote character's CFrame: snaps and jitter.
- **`GroundController` swap**: frame-rate dependent accel reports and a full controller migration; not worth it here.
- **Trusting forum numbers**: many threads are old or untested. Every value above is a start point for a playtest, logged at 30, 60 and 144 fps.

## Open questions for the owner
1. Motion blur: remove (recommended), keep turn-only at a lower cap, or keep as is?
2. OK to move sprint and crouch speed to the client with a server velocity check (needs a security review)?
3. Add a "Camera motion" slider and FOV slider to settings?
