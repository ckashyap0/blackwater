# R51 research: animation for BlackWater (2026-12-15)

Web research plus a read of the repo and the vault. No project file, vault note or Studio object changed. One read-only Luau probe ran in the Game place (Edit) to read three properties; it wrote nothing.

Markers: **[official]** = create.roblox.com docs, Roblox staff DevForum posts, or the Roblox Studio MCP best-practice and skill text. **[community]** = DevForum users, press, student or blog summaries. **[UNCONFIRMED]** = I could not confirm it from a primary source, or it needs a test in this project.

---

## 1. What BlackWater does today

### 1.1 The big picture
- The Game place plays **no uploaded animations and no AnimationTracks** for its NPCs or set pieces. A grep of `places/` finds no `LoadAnimation`, `AnimationController` or `IKControl` use. Every NPC, object and camera motion is Luau that writes `Bone.Transform`, `Motor6D`/`AnimationConstraint.Transform`, `CFrame` or `Camera.CFrame` each frame.
- Almost all of it runs **on each client, for that screen only**. The server publishes a state or a server-time stamp (attributes such as `GateOpenedAt`, `DoorStartedAt`, `GreyFaceAt`, `EHWorkProgress`), and every client draws the motion on its own clock. Vault `Gotchas.md` records the rule: client clock for scripted animation, `dt` clamped to 1/30 s.
- Authoring path for Marty: key poses in Blender, exported as armature-space deltas into Luau config tables (`Config/MartyPeekPoses`, `MartyF3Poses`, `MartyF4Poses`, `MartyFacePoses`, `MartyScreamPose`, `MartyGlitch`). Vault `Art Pipeline/Rig Posing and Open Cloud Import.md` explains why: Open Cloud FBX imports drop animation clips, so poses are applied in code.
- R48 (2026-12-12) added a `local REALISM = true` switch to every Marty file: saccade head motion, breathing, weight shifts, springs, crossfades. Per `tasks/` handover, these were seen in a Studio playtest except the grey face, the F4 vanish, multiplayer and phones.
- `tasks/R50_game_score.md` scores "Characters and animation" **5/10**: one sampled idle, static peek poses, "never walks on screen", no first-person hands so cranks and levers move by themselves, no player action animations. Note: the code does have a ground-driven Marty walk (Floor 4 chase) and crawl cycles (Floor 3 roof), so "never walks" means in the calm scenes.

### 1.2 NPCs
| What | File (under `places/game/src/ReplicatedStorage/Game/Shared/`) | How it moves |
|---|---|---|
| Marty, yard / Level 5 / Level 3 arrival (tag `MartyNPC`) | `Utilities/MartyNPC.luau` | Samples one `KeyframeSequence` `Anim_Idle` inside the model by hand (linear lerp per bone), clock drifts about 6% so the loop never repeats exactly. Layers on top: head saccades and holds (springs at rates 22 and 13), body turns 0.35 s after the head only past 35 degrees, a head dip and blink as anticipation, chest takes 25% of big head turns, breath 0.6 degrees every 3.6 to 4.6 s, 1 degree hip weight shift every 6 to 14 s, blinks via `FaceControls` every 2 to 6 s. On Level 3 (`TalkSets L3A`) he holds your eye too long, breathes at 30%, then looks away slowly. Detail layers only within 60 studs and on screen; skipped past 160 studs. RenderStepped. |
| Marty rig library | `Utilities/MartyRig.luau` | Builds the `PeekRig` (M4 skin, 40 bones incl. face) and turns Blender pose tables into bone Transforms once. Easing set, per-bone delays (`STAND`: hips lead, chest +0.2 s, head +0.4 s), `Pose`, `BlendFrom`, `Snapshot`, `Nudge` (turn a bone and keep children planted), `Cycle` with gait re-timing so planted feet and hands do not slide, a second-order spring follow for chest and head, a breath curve, `Idle`, `Locomote` (0.12 s crossfade between hold and cycle), face mixing from Blender face poses. |
| Floor 5 corner peek | `Utilities/MartyPeek.luau` | Four Blender poses (A peek, B face in, C retract, D gone). R48: fingers first, then half the face creeps out 1.6 to 2.4 s while you are not looking straight at the corner; freezes when caught (0.15 s of straight look), stare 0.6 to 1.4 s, 4 degree head tilt, retreat head first with hands last (0.35 to 0.5 s, quart in-out). Sting and heartbeat only when caught. One copy per screen, parented to the camera. |
| Level 3 grey face | `Utilities/MartyGrey.luau` | Static `GreyRig` behind booth glass. Only the head turns, late (0.35 to 1.2 s), clamped to 14 degrees yaw and 6 degrees pitch, plus one 2 degree settle tilt. No breathing on purpose. Appears and leaves only while the bulb is off. |
| Lift door bang, scream | `Utilities/MartyAnim.luau` | Spline (Catmull-Rom/Hermite) through key poses, anticipation, overlap (head +0.035 s, forearms +0.05, hands +0.08), irregular rhythm. |
| Roar | `Utilities/MartyRoar.luau` | Keyed roar on a smooth spline, worst case about 4.8 degrees per frame at 60 fps. |
| Floor 4 chase, core room, scares | `Utilities/MartyFloor4.luau`, `MartyF4Core.luau`, `MartyF4Scares.luau` | Walk driven by ground covered (feet never slide), freeze mid-step in a beam, held-by-neck pose for other players in `PreSimulation`. Scares are once each, spaced by `ScareLedger`. |
| Floor 3 roof crawler | `Utilities/MartyF3Client.luau` | Baked crawl cycles from `MartyF3Poses`, stop-start crawl, glances, drop and climb. "Mimic" scare clones a crewmate and turns its neck too far. |
| Death scene | `Utilities/MartyDeathCut.luau` | Camera owned for 4.5 s, hit-stop, trauma-style shake, bone-driven scream face. |
| Lift flash, vanish | `Utilities/MartyFlash.luau`, `MartyGlitchFx.luau` | One held frame, 2-frame exposure dip; 0.42 s black poof with eye flash. |
| Hale (gatehouse) | `Utilities/FrontDeskNPC.luau` (v7) | 30-bone rig. Procedural typing word by word at uneven 0.09 to 0.2 s, finger strike at the knuckle, reading glances every 8 to 13 s, attends and nods during CHECK IN, looks at the local player during talk. Aim split 40% neck / 60% head, every channel on a critically damped spring. `BindToRenderStep` at Camera+2. |

### 1.3 Objects and set pieces
- **Job objects** (`StarterPlayer/StarterPlayerScripts/GameClient/Controllers/SetPieceController.luau`, `_MachineStep`): a target with `SpinRef` or `LeverRef` turns that part by `EHWorkProgress` (server, reports 4 times a second from `Utilities/WorkInput.luau`), smoothed with an exponential follow at rate 8. Defaults: 360 degrees per work unit for spins, 70 degrees for levers. No end stops, no resistance, no breakaway. Pump strokes give a short view kick (`WorkInput.luau`). No haptics anywhere in the project (grep for `HapticService`/`HapticEffect`: none).
- **Lift doors**: server writes only the rest positions; each client slides the leaves on a local clock steered softly onto the server clock (`ServerScriptService/GameServer/Services/ElevatorService.luau` `_Doors`, `Controllers/ArrivalController.luau` `_Doors`). Fixed in Nov after doors "glitched and jumped".
- **Gates**: `Controllers/MechanismController.luau` (yard gate: smootherstep open, heavier close with a slam and a small rebound), `Utilities/GateCut.luau` (Level 5 gate shot).
- **Beats and effects**: `Utilities/SetPieceFX.luau` (bursts, light sequences with flicker, beacons, `Shake`: noise-based, decays with (1-u)^2, rotation about 1.15 degrees and translation 0.3 studs per unit amplitude, removed again before the next camera update).

### 1.4 First-person camera
- `StarterPlayer/StarterCharacterScripts/WalkEffect.client.luau`: one stride clock shared with held items. Bob 0.066 studs walk / 0.14 sprint, sway 0.052 / 0.13, roll 0.36 / 1.1 degrees, small nod per footfall, uneven left/right steps, quick rise and slow settle. Added after the camera module and removed before it, so it never drifts the aim.
- `SwayEffect.client.luau`: mouse-look roll, keyboard and mouse only, off in vents and during Crank/Lever work.
- `Controllers/CameraController.luau`: crouch spring, vent crawl eye, body fade on look-down. `Controllers/ImmersionController.luau`: motion blur on turns, panting, landing thumps. `Controllers/CrouchPoseController.luau`: crouch pose on every character in joint Transforms after the Animator (handles Motor6D and AnimationConstraint).
- Reduced motion: `WalkEffect`, `SwayEffect`, `MartyFear` and several controllers read `EHReduceMotion` or `GuiService.ReducedMotionEnabled`. **`SetPieceFX.Shake` and `Utilities/Cinematic.luau` do not.**
- No visible first-person hands (owner rule; vault `Project/Owner Taste.md`, C12). The flashlight keeps its motion.

### 1.5 Camera cuts
- `Utilities/Cinematic.luau` + `Config/Cinematics.luau`: server stamps `CineId`/`CineAt`; every client plays the same shots from server time. Shots move between marker parts or orbit a model; eases `Linear`, `Sine` (default), `Quad`; FOV ranges; letterbox; 0.35 s fades; jolts; colour grades over time. House rule: cuts 3 to 8 s; shake during cuts under about 0.2.

### 1.6 Compatibility risk found while reading
- `Utilities/MartyF3Client.luau` (mimic scare, about line 950) and `Utilities/MartyFloor4.luau` (held-by-neck pose, about line 1784) only act when a player joint `IsA('Motor6D')`. Under the Avatar Joint Upgrade, R15 player joints are `AnimationConstraint`s (section 2.2), so both effects would silently do nothing. Whether the Game place already has the upgrade on is **[UNCONFIRMED]**: the probe could not read `StarterPlayer.AvatarJointUpgrade` (needs a higher capability). It read `CharacterBreakJointsOnDeath = false` (the new template default) and `AuthorityMode = Automatic`. `CrouchPoseController`, `HazardController`, `ArrivalDrive` and `EquipmentController` already handle both joint types.

---

## 2. Facts, with sources and dates

### 2.1 Animation Graphs (new in 2026)
- Full release **2026-07-15**: "Animation Graphs are now available for all games." Clips and graphs share one asset definition and run in live games. Nodes: Clip, Sequence, Random Sequence, Blend1D, Blend2D, Select, Priority Select, Over, Add, Subtract, Mask, Graph Output. Parameters are Number, String, Boolean or Enum; scripts set them with `AnimationTrack:SetParameter("Name", value)`. "Graphs and their parameters replicate automatically in both Server and non-Server Authority modes." Editor supports AnimationController targets. Existing `LoadAnimation` scripts keep working. No IK or procedural node is listed. Users asked for loading clips by ID, clip-end detection, markers, nested graphs and inertialization. **[official]** https://devforum.roblox.com/t/full-release-animation-graphs-create-complex-character-motion-visually/4739840
- State Machine and Luau Expression nodes, full release **2026-11-19**. Transitions: "Wait For" an expression over graph parameters or "Finished"; Length (blend seconds); Curve (easing); Priority. Expressions read only graph parameters, `math` only, no tables, `require` or DataModel access. **[official]** https://devforum.roblox.com/t/full-release-state-machines-and-luau-expressions-in-animation-graphs/4997058
- Roblox's current best-practice entry (Studio MCP `get_best_practices`, updated **2026-12-15**): graphs replace "Blending tracks with AdjustWeight", "Animate script edits" and "Script state machines that choose which track plays". Prefer number and boolean parameters, **16 at most**. Drive NPC graphs from the server, player graphs from the owning client. Docs: https://create.roblox.com/docs/animation/graph-editor.md **[official]**
- Roblox planned for Early 2027 a new default movement with "motion matching and root motion" (RDC26, 2026-09). **[official]** https://devforum.roblox.com/t/rdc26-what-we-announced/4865880

### 2.2 Joints, procedural motion and IK
- Avatar Joint Upgrade: R15 avatars spawn with `AnimationConstraint` and `BallSocketConstraint` joints instead of Motor6Ds. Best-practice text (2026-12-15): "from February 18, 2027 every R15 game gets them with no opt-out"; writing C0/C1/Part0/Part1 errors; "set joint.Transform = offset * joint.Transform in a client PreSimulation handler unless Animator.EvaluationThrottled"; "Use IKControl for look-at"; don't move RigAttachments. **[official]** https://create.roblox.com/docs/reference/engine/classes/AnimationConstraint.md . The March 2026 notice put phase 2 (opt-out) in May 2026 and said saved NPC models are not affected; scripts should search with `FindFirstChild(name, true)`. **[official]** https://devforum.roblox.com/t/action-required-advancing-avatars-on-roblox/4541689 . I could not find the Feb 18, 2027 date in a DevForum post. **[UNCONFIRMED date, source is the MCP best-practice text only]**
- Task scheduler: "Motor6D transform changes should be done on the PreSimulation event. If you don't, Animators will overwrite changes on the next frame." "Don't connect/bind functions to the render step unless absolutely necessary." Use `BindToRenderStep()` for strict order. The page says nothing about `Bone.Transform`. **[official]** https://create.roblox.com/docs/studio/microprofiler/task-scheduler . Whether an Animator overwrites `Bone.Transform` written in RenderStepped is **[UNCONFIRMED, needs a test]**.
- IKControl: the EndEffector can be "A BasePart or Bone in your character rig"; the control sits under a Humanoid or AnimationController. **[official]** https://create.roblox.com/docs/animation/inverse-kinematics . Users report twisting on multi-bone skinned chains and SmoothTime/Weight glitches with LookAt. **[community]** https://devforum.roblox.com/t/ik-controls-are-now-out-of-beta/2156480

### 2.3 AnimationTrack basics
- `Play(fadeTime, weight, speed)` defaults 0.1 s, 1, 1. `Stop` and `AdjustWeight` default to a 0.1 s fade. `GetMarkerReachedSignal(name)` fires on named markers. `AdjustSpeed(0)` then set `TimePosition` freezes a pose. `TimePosition`, `Speed`, `WeightCurrent` are "Not Replicated". `SetParameter`/`GetParameterDefaults` exist on tracks. **[official]** https://create.roblox.com/docs/reference/engine/classes/AnimationTrack

### 2.4 Replication, ownership, throttling
- Rule as summarised from the Animator reference: animations played by a client replicate only for an Animator in that player's character; an Animator outside a player's character must be loaded and started on the server to replicate; the Animator must be created on the server; tracks on a locally created Animator do not replicate. **[official per search summary of Animator.md; the HTML page I fetched did not show this text, UNCONFIRMED wording]** Forum threads disagree about client-owned NPCs. **[community]** https://devforum.roblox.com/t/animator-not-replicating-animations/3033937
- For BlackWater this matters little: every Marty copy is built locally on purpose (one per screen), so a locally created Animator is the right fit and nothing should replicate.
- Animation throttling: `Animator.PreferLodEnabled` (default true) is "only a hint"; throttling "is applied only to characters that are remotely simulated" and hits off-screen and far characters harder. 2022-09-01. **[official]** https://devforum.roblox.com/t/phasing-out-workspaceclientanimatorthrottling/1968212 . `Animator.EvaluationThrottled` is readable each frame. **[official]** https://create.roblox.com/docs/reference/engine/classes/Animator
- Animation assets use asset privacy. They can be shared with groups and experiences from the Creator Hub. Group animations stopped working across group experiences for some teams in 2025. **[community]** https://devforum.roblox.com/t/sharing-animation-assets-with-connections-and-groups/3892540 , https://devforum.roblox.com/t/group-animations-no-longer-automatically-accessible-across-group-experiences-causing-critical-production-failures/4079089 . Rule of thumb: upload animations to the group that owns both places (281081000).

### 2.5 Getting animation in (Blender, editor, cloud, AI)
- Animation Clip Editor (ACE) importer, GA **2026-03-31**: same code path as Import 3D, imports FBX **and glTF**, several clips per file, saves clips to `ServerStorage/RBX_ANIMSAVES`; "a separate step is still required to upload them". **[official]** https://devforum.roblox.com/t/studio-beta-animation-clip-editor-improved-importing-and-gltf-support/4260501
- Animation Import Improvements, **2026-08-04**: Rig Type R15 or Custom, Rest Pose Source, "Imported Rig (Zeroed Rotations)", Rig Scale (1 stud = 0.28 m). Staff: custom Blender rig workflows are still being worked on. Users: Blender bones not aligned the Roblox way can play back wrong; try Zeroed Rotations. **[official + community]** https://devforum.roblox.com/t/animation-import-improvements/4775593
- ACE now evaluates keys and curves the same way as the engine (cubic ease fix), **2025-09-24**. **[official]** https://devforum.roblox.com/t/animation-clip-editor-update-better-authoring-playback/3956668
- Open Cloud Assets API lists **Animation** as creatable from `.rbxm`/`.rbxmx`, 20 MB per call; content updates only for `.fbx` Models; "rbxm or rbxmx files edited outside of Roblox Studio might not upload or function". **[official]** https://create.roblox.com/docs/cloud/guides/usage-assets . A forum post shows an rbxmx Animation upload refused "not supported yet". **[community]** https://devforum.roblox.com/t/open-cloud-upload-support-for-more-asset-types/4022082 . So the old vault note "FBX clips don't survive Open Cloud" is still true for FBX, but an rbxm holding a KeyframeSequence saved from Studio may upload as an Animation. **[UNCONFIRMED, test once]**
- `AnimationClipProvider:RegisterAnimationClip` makes a temporary ID for Studio testing only; it is "not designed to work" across a real client and server. **[official + staff-linked]** https://create.roblox.com/docs/reference/engine/classes/AnimationClipProvider.md , https://devforum.roblox.com/t/animationclipproviderregisteranimationclip-animations-dont-play-on-client-side-when-in-multi-client-testing-mode/2249245 . Do not build on it.
- Adaptive Animation: a custom rig with `HumanoidRigDescription` (15 joints mapped) can play any R15 animation. **[official]** https://create.roblox.com/docs/characters/adaptive-animation . Marty's bones use R15 names, so he might accept R15 clips. **[UNCONFIRMED for his rig]**
- `generate_animation` (Studio MCP skill `rbx-generate-animation`, read 2026-12-15): text prompt to one character's R15 body motion, or R6 to R15 upscale; saved as a KeyframeSequence in `ServerStorage.RBX_ASSISTANT_ANIMGEN`; for external MCP clients **every generation is also published as a new Animation asset**; fingers, faces, props and scene contact are unreliable. **[official]** A Nov 25, 2026 blog says up to 10 s per clip. **[community, UNCONFIRMED]** https://www.obby.fun/blog/roblox-studio-ai-animation
- Moon Animator 2 and similar plugins: not researched for 2026. **[UNCONFIRMED current state]**

### 2.6 Faces and meshes
- Face animation: the editor keys FACS values as 0 to 1 tracks that map to `FaceControls`; Animation Capture can track a face from video. **[official]** https://create.roblox.com/docs/art/characters/facial-animation/animate-heads
- Mesh limits: 20,000 triangles per mesh; at most 4 bone influences per vertex; no bone-count limit stated. **[official]** https://create.roblox.com/docs/art/modeling/specifications

### 2.7 First-person comfort, accessibility, haptics
- Roblox Reduce Motion maps to `GuiService.ReducedMotionEnabled`; replace motion with fades when true. **[official]** https://create.roblox.com/docs/production/publishing/accessibility , https://devforum.roblox.com/t/introducing-accessibility-settings/2723187
- Xbox Accessibility Guideline 117: avoid camera shake, camera bobbing and motion blur, or let players turn them off; example of a head-bob intensity slider. **[official, Microsoft]** https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117
- A 2019 study found higher cybersickness with a head-bobbing navigation method (VR). **[community/academic; flat-screen effect UNCONFIRMED]** https://link.springer.com/chapter/10.1007%2F978-3-030-23560-4_47
- `HapticEffect` instances can ship in live games; they target phones with haptic hardware and PlayStation/Xbox pads. Users report bugs with `Ended` and `Stop`. **[official + community]** https://devforum.roblox.com/t/full-release-you-can-now-publish-haptic-effects-in-your-experience/3660577 , https://create.roblox.com/docs/reference/engine/classes/HapticEffect
- PC frame-rate cap is a player setting (default 60, up to 240); mobile is reported as a hard 60 cap. **[official PC / community mobile]** https://devforum.roblox.com/t/introducing-the-maximum-framerate-setting/2995965 . Design every curve for 30 to 240 fps.

### 2.8 Craft: life, weight, horror, cameras
- Game animation fundamentals (Jonathan Cooper, *Game Anim*, 2nd ed. 2021): Feel, Fluidity, Readability, Context, Elegance; transitions must stay as fluid as the clips. **[community summaries of the book]** https://www.routledge.com/Game-Anim-Video-Game-Animation-Explained/Cooper/p/book/9780367707651 , 12 principles applied to games: https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games
- Weight without hands: in Frictional's games a grabbed object lags behind your mouse, which sells weight on doors, cranks and switches (PC Gamer, Tom Senior). **[community]** https://www.pcgamer.com/the-weighty-doors-and-switches-of-soma
- Uncanny motion: Mori claimed movement deepens the valley; a 2015 review found "inconsistent support"; fMRI work by Saygin's team points at a **mismatch** between human looks and non-human motion as the trigger. **[academic via summaries]** https://spectrum.ieee.org/the-uncanny-valley , https://www.frontiersin.org/articles/10.3389/fpsyg.2015.00204/pdf
- Uncanny NPC design: "almost lifelike but not quite", movement that is subtly off, repetition. Game Developer, 2023-07-19. **[community]** https://www.gamedeveloper.com/design/designing-the-uncanny
- Camera shake: Eiserloh (GDC 2016) warns that jittering translation can put the camera inside walls. **[community recap; trauma formula details UNCONFIRMED from the primary]** https://gdcvault.com/play/1023146/Math-for-Game-Programmers-Juicing . John Nesky's "50 Camera Mistakes" (GDC 2014) is the standard checklist. **[overview only]** https://gdcvault.com/play/1020460/50-Camera
- Tweens on the server replicate as a stream of property changes and look choppy; play visual tweens on clients from parameters or a timestamp. **[community]** https://devforum.roblox.com/t/why-tweens-are-smoother-on-the-client-side/1683756
- Many NPCs: AnimationController is lighter than Humanoid. **[community]** https://devforum.roblox.com/t/are-animation-controllers-more-performant-than-humanoids-if-i-want-to-play-animation/3126754

---

## 3. Recommended animation spec for BlackWater

### 3.1 Architecture decision
1. **Keep the code-driven pose system for scares and set pieces.** Peeks, the grey face, the flash, the drum peek and the death cut depend on what each camera sees. They need per-frame logic, and they already meet the bar. Nothing in 2.1 to 2.5 makes them better.
2. **Run one spike before any migration**: can an `AnimationController` + `Animator` created on the client drive a local Marty copy's Bones, with the R48 layers (`MartyRig.Nudge`, springs) written on top without being overwritten? Pass = bones show clip plus layers at 60 fps and 30 fps, no fight, no pop. If it passes, author long loops (idles, talk gestures, walk and crawl cycles) as real clips: Blender, ACE import (glTF or FBX, Rig Type Custom, Zeroed Rotations if needed), publish to group 281081000, play locally. Gains: the curve editor, markers for footsteps and line beats, Animation Graph blending, the owner can tweak clips without code. If it fails, keep `MartyRig` and add pose sets.
3. **Do not use `RegisterAnimationClip` at run time** (Studio only).
4. **Fix the joint-type risk now** (1.6): find player joints by class, accept `Motor6D` or `AnimationConstraint`, write `.Transform` in a client PreSimulation handler, skip when `Animator.EvaluationThrottled`. Low effort, avoids silent failures from Feb 2027.

### 3.2 Global rules and numbers
These are BlackWater targets, not Roblox limits. Many restate what the code already does, so new work matches it.

- **Clock**: every custom animation uses `dt` clamped to 1/30 s, and server stamps for shared moments. Test at 30, 60 and 144 fps.
- **Easing**: Quart in-out for motors, fades and pose changes; smootherstep or Sine for camera moves; ease-out (fast start, soft finish) for reactions; ease-in for pull-backs and drops. **No Back, Elastic or Bounce.** Overshoot only from mass (a spring), never above 1.5 degrees on props or 3 degrees on a body part.
- **No pops**: outside an intended snap, no bone or prop turns more than 10 degrees in one 60 fps frame. Intended snaps (the F4 neck cracks, the yank) last 1 to 3 frames and land on a sound.
- **Transitions**: body pose crossfades 0.25 to 0.4 s; head look shifts 0.05 to 0.15 s (saccade) then a hold of 0.4 to 3 s; body follows the head 0.3 to 0.4 s later and only past about 35 degrees.
- **Overlap**: hips lead; chest +0.03 to 0.2 s; head +0.035 to 0.4 s; hands last. Nothing stops on the same frame.
- **Life layer on any held human pose**: breath 0.5 to 0.8 degrees chest every 3.2 to 4.6 s with a pause, uneven per breath; weight shift about 1 degree every 6 to 14 s; sub-degree head drift from noise, never a sine; blink every 2 to 6 s, 0.13 s, 15% double blinks.
- **Loops**: no loop shorter than 8 s reads as unique. Time-warp loops by about 5% with noise (as `MartyNPC` does) or chain 2 to 4 variants at random.
- **Feet**: a planted foot moves less than 0.02 studs per frame. Walk speed comes from ground covered, never the other way round.
- **Horror timing**: change **one** human cue at a time (too long a stare, no breath, a head turn that is too smooth, a blink that never comes). Two wrong cues at once read as a glitch, not a person. Big moves only behind sight lines or in darkness. Keep the `ScareLedger` spacing (25 s dread, 90 s jump).
- **Camera, walking**: keep today's bob (0.066 / 0.14 studs), roll (0.36 / 1.1 degrees) and sway. Reduced Motion scales every camera layer to 0 except fades and FOV changes.
- **Camera, shake**: rotation-led. At most 1.5 degrees peak and 0.1 studs translation in play, 0.2 amplitude in cuts (house rule). Hits 0.3 to 0.6 s, decay (1-u)^2, noise-based. Honour Reduced Motion. Never roll the horizon in play.
- **Camera, interaction nudge** (replaces hands): on job start the view eases 0.08 to 0.12 studs toward the target and pitches 2 to 3 degrees toward it over 0.25 s (Quart out), returns over 0.4 s. Effort pulses (crank turn, pump stroke) are 0.3 to 0.6 degree kicks. Pair each with a sound and, on phones and pads, a `HapticEffect`.
- **Objects**: motors (doors, gates, lifts) use an S-curve with a slow last 5 to 8% and an end clunk. Hand-worked objects (valves, levers, pumps) use a spring with mass: the shown angle trails effort by 0.1 to 0.2 s, the first 5 to 10% of travel takes about 1.5x effort (breakaway), the last 5% decelerates into a hard stop with one clunk and a 0.5 degree view kick. All visual motion on clients from server progress or stamps; the server writes only rest states.
- **Cuts**: 3 to 8 s per cut, 2 to 5 s per shot, at most 3 shots. Moves ease in and out (Sine or Quart). FOV change at most 8 degrees per shot. Roll at most 3 degrees, only in cuts. Cut on an action or a sound, not mid-move. Return control with the 0.35 s fade facing where the player faced.
- **Performance**: at most 1 hero NPC (Marty or Hale) at full detail per screen, plus up to 3 crewmates; life layers only within 60 studs and on screen; skip all bone work past 160 studs. Target under 0.5 ms of animation Luau per rig per frame on a mid phone in the MicroProfiler. **[UNCONFIRMED budget, measure it]** Prefer one RenderStepped/BindToRenderStep loop per system; Heartbeat for anything that must run while the window is minimised.

### 3.3 Prioritised work list

**P1. Job objects (crank, lever, pump, valve, hold).** Highest screen time; the score names it ("cranks and levers move by themselves").
- Replace the rate-8 follow in `SetPieceController._MachineStep` with a per-object spring (mass, breakaway, end stops, clunk), driven by local effort from `WorkInput` and corrected toward the server's `EHWorkProgress`. Per-object tuning in config attributes (`SpinMass`, `LeverStop`).
- Add the interaction nudge, effort kicks, haptics and contact sounds (grip squeak at start, ratchet per quarter turn, end clunk).
- Optional, owner's call: a short shadow or sleeve cue is the only "body" allowed. White hands stay out. If the owner wants hands later, only dark worn work gloves and sleeves, only during jobs.
- Tools: Luau, `HapticEffect`, PSE sounds already licensed. Test: per-object angle log over a full job at 30 and 60 fps; check no pop over 10 degrees per frame; 2 players on one wheel (`Sync`); phone emulator; Reduced Motion on.

**P2. Marty's calm presence (yard, Level 5 arrival, Level 3 arrival).** The score asks for idle variety, a turn and a step back out of sight.
- 3 idle variants of 10 to 16 s (hands in pockets shift, a look at his watch, a slow scratch of the neck) chained at random, plus a talk set: 4 to 6 small gesture beats (open hand, a nod, a shrug) fired on `MartyTalk` line starts. A "turn to leave" (head, then chest, then a step) and a "step back out of sight" used by `MartyDirector` moves.
- Tools: Blender `BW_Marty_M6.blend`; if the spike in 3.1 passes, ACE import and publish; if not, pose tables through `MartyRig.Cycle`/`Pose`. Facial: keep the bone-driven Blender face; blinks via `FaceControls` where present.
- Test: Studio playtest with the floor skip; log head and body yaw, check the body-follows-head delay; a 5 minute idle watch for visible repeats; 4 clients to confirm each screen sees him turn to its own player.

**P3. Crewmates as seen by other players.** In co-op you watch three bodies all run long.
- Check what the default `Animate` set looks like under BlackWater lighting with the flashlight arm pose and crouch. If it reads cartoonish, make a grounded work-crew set (walk, sprint, idle, crouch walk) as one Animation Graph with `Speed` and `Crouch` parameters, played from the owning client. Placeholders can come from `generate_animation` ("a tired worker walks forward at a steady pace, shoulders slightly slumped"), then cleaned in ACE. Each generation publishes a permanent asset, so ask the owner first.
- Test: 2 to 4 clients, side by side at 30 fps; foot slide check; crouch and flashlight layered on top.

**P4. Lift doors and gates.**
- Keep the client clock. Add the S-curve, a 60 to 100 ms lag on one leaf, a seal clunk with a 0.3 degree nudge for passengers, and once per run on a failing floor a door judder (a stop of 0.2 s at 40% open) as the "wrong timing" beat.
- Test: late joiner during a slide; packet loss in the network simulator; log leaf positions for jumps.

**P5. First-person camera unification.**
- Route `SetPieceFX.Shake`, `Cinematic` jolts, `MartyDeathCut` and the pump kick through one shake budget that honours Reduced Motion and the 3.2 caps. Add a landing dip (0.15 studs, 0.12 s down, 0.3 s up) if `ImmersionController` lacks one **[UNCONFIRMED whether it exists]**. Consider a head-bob strength setting (XAG 117).
- Test: toggle `EHReduceMotion` and the Roblox Reduce Motion setting; every effect must fall back to fades.

**P6. Camera cuts.**
- Add `Quart` to the `Cinematic` ease list for fades and settles. Audit existing cuts against 3.2 (Level 1 Reveal is 12.8 s across 3 shots: over the 8 s house rule, so ask the owner).
- Test: play each cut on PC and phone emulator; count shots and seconds; check control returns facing the right way.

**P7. Hale.** Already strong. Add one idle break every 40 to 70 s (rolls his neck, rubs his eyes) and check his talk gaze still uses the spring split. Low priority.

**P8. Maintenance.** The joint-type fix from 3.1 item 4. Run it before Feb 2027.

### 3.4 Tools per job
| Job | Tool |
|---|---|
| Key poses, clips | Blender (vault `.blend` files), export pose tables (existing scripts) or FBX/glTF clips |
| Clip clean-up, markers, curves | Animation Clip Editor (engine-accurate since Sep 2025) |
| Blending, state logic for crew and Marty loops | Animation Graph Editor (Avatar tab), parameters only from scripts |
| Placeholder body motion | `generate_animation` (owner OK first: it publishes assets) |
| Scares, peeks, gaze, breathing layers | Luau (`MartyRig`, `MartyNPC`, `MartyPeek` patterns) |
| Look-at on standard rigs | IKControl LookAt; on Marty's skinned chain keep the code gaze (IK twisting reports) |
| Objects | Luau springs on clients from server progress; TweenService only for simple one-shot props on clients |
| Feel without hands | camera nudge, sound, `HapticEffect` |

### 3.5 How to test any animation change
1. **Numbers first.** Log per-frame bone or prop angles and positions to the console for one beat, then check: max step per frame, planted-foot drift, delays between head and body. Screenshots lag the game by seconds (vault `Gotchas.md`), so timing proof comes from logs.
2. **Frame rates.** 30, 60 and 144 fps. Same motion, same timing.
3. **Playtest path.** `ElevatorDebug` floor skip, then the beat's debug hook (`L3:Do=`, `L3:Stage=`, scare force flags). Confirm the next floor still loads and the console is clean.
4. **Multiplayer.** 2 to 4 clients: each screen sees its own copy, nothing doubles, late joiners land mid-motion without a jump.
5. **Phones.** Device emulator plus MicroProfiler; `EHLowFx` path; the 0.5 ms per rig target.
6. **Comfort.** Reduced Motion on: no shake, no bob, no roll; fades still work.
7. **Eyes last.** Studio MCP `video_capture` or a screen recording, reviewed at half speed for pops, slides and same-frame stops. Then an owner look.
8. **Report** what was seen and what was not (multiplayer, phones, audio by ear), as R48 did.

### 3.6 Open questions for the owner
1. Job feedback without hands (recommended), or dark gloved work hands only during jobs?
2. May the agent publish new Animation assets to the group (needed for ACE clips, graphs and `generate_animation`)?
3. Level 1 Reveal cut runs about 12.8 s: keep, or trim to the 8 s rule?
