# R67: make BlackWater truly scary, smooth and wanted (order of 25 December 2026, evening)

Lead: Chinmay's agent, session `local_7d27e349-ca1c-40be-9913-c6f60337869a`. One page for everyone who works on this. Results go into the files named below, not into chat.

## The owner's words (Chinmay, in the lead's chat, 25 December, about 5:50 PM; shortened only where a sentence repeats)
> i need you to use urself and astra agents to get this work done mainly you though. I need agents for EVERYTHING. like 3 agents should be running alongside yourself.
> first research. find games LIKE our genre and specific gameloop and RESEARCH on how they became successful. more specifically, find ways to newly scare while keeping it fun and not boring. the user should WANT to stay and we need a genuinely terrifying game to do that.
> floor 4 is almost done. the main thing that needs fixing: the jumpscares are hella repetitive. so find an alternative jumpscare using blender and marty rig to make it genuinely scary, specifically when the player turns the big red button on. also make the cutscene more smooth and better.
> sfx on floor 3 is awful right now. research on popular sounds, common sounds and sounds people find most scary and utilize those concepts and have astra build realistic sounds. be consistent. at once there could be 1000 sounds all up in your face and the other there can be like 2, it's fine to do that sometimes but the sounds should all flow together. so download skills within those categories as well to help.
> i had my claude make a jetpost note, so check it out. we made jumpscare ideas but once again it feels very repetitive. it should feel genuinely terrifying. sometimes its so dark i dont even realize where the guy is. the lights should shine enough where its still scary whilst being realistic but also not too much where its not scary.
> we have the rough animations but i want you to identify what each animation we are making is for, look at other games, look at how good or bad the current thing is and i need final polished animations for ALL of floor 3 for marty. take notes from floor 4, i came up with a good slow mo idea, you shouldnt reuse but rather use these experiences to help yourself identify what is AMAZING. study human physiology and their perception. LOOK online and find references which can be utilized. go do things YOURSELF and be proud of it.
> FIX THE shaders, a huge problem on floors especially 3 and 4, it loads when you walk to it and even in the elevator. this should be a SEAMLESS experience with high quality and optimized enough to run cleanly and smoothly on any device without this shader and reflections and texture loading crap.
> use blender. this is a long task, so after one draft have agents review, give feedback, and overall return to our gameplay loop. we are trying to get people to LIKE our game and be SCARED of it. honestly its not meeting those standards on floor 3. you did stuff we like before, check vaults, past conversations, past everything, look at our current style and what we like and build upon it. also the animations need huge fixing on floor 3, its just a rough draft with so many errors. we need it to be innovative, make no mistakes.
> tell this to existing or new chats

## Rules that stay
- Ryan's (Jetpost, 5:32 PM): no progress bars, torches never go out, one steady objective line per part, nothing moves the camera on a heartbeat or in a chase. Ryan's Floor 3 start stays (Chinmay, 25 December). Read `tasks/Ryan_Dec25_floor3_terrifying.md`.
- Chinmay's yes to jump scares on Floor 3 came with this advice from the lead: few of them, so Marty stays unsettling. Every scare needs a build, a hit and an after, and no two of the same kind back to back.
- Audience 13+: no gore, no white flashes, at most three darks a second. Keep the switches for reduced motion and reduced flashing.
- Models: `tasks/R63_quality_bar.md`. Style and taste: CLAUDE.md, the vault (`00 Home.md`, Agent Playbook, Gotchas) and past notes in `tasks/`.
- One Studio: take a turn with `C:/Users/chinm/blackwater/tools/studio/turn.py` (the copy in the main folder). One Blender at a time on this PC, previews count, none while someone plays in Studio. Never roll the place back, never push main's scripts over newer live ones (compare first), back up before you change, no publishing.
- Skills already installed and meant for this: `roblox-audio`, `roblox-animation-vfx`, `roblox-game-design`, `roblox-player-psychology`, `roblox-lighting`, `roblox-performance`. If you find a better one outside, send the lead its name and source; the lead asks Chinmay before anything is downloaded or installed.
- Astra (Codex) is out until Sunday 27 December, 8:19 AM. From then on use it as CLAUDE.md says (git worktree, never Studio).
- **Usage: weekly 87% tonight, reset Monday 28 December, 4 PM.** So tonight every session does step 1 only (small: about 15 tool calls, no Blender, no Studio changes, no subagents), commits and pushes it, puts its own id into `C:/Users/chinm/.claude/blackwater_resume.txt` and stops. Step 2 starts after the reset, or earlier if Chinmay lifts the limit in that session's own chat.

## Who does what
| Part | Session | Step 1, tonight | Step 2 | Files |
|---|---|---|---|---|
| A. What makes people stay and what scares them | lead | research on games like ours, fear and perception; what is wrong on Floor 3 from the playtest | scare plan for Floors 3 and 4 (what, when, how often), light so he can be seen, reviews of all parts | `tasks/research/R67_games_and_fear.md`, `tasks/R67_floor3_diagnosis.md` |
| B. Marty's animations, all of Floor 3 | marty-anim (new) | table of every Floor 3 animation: what it is for, how good it is now, what other games do, what it should be | final animations in Blender on the Marty rig, one at a time, best first; also the body for Floor 4's button scare | `tasks/R67_marty_animations.md` |
| C. Sound, Floor 3 first | sound (new) | research on sounds people fear; table of every sound on Floor 3 (when, how loud, how many at once), what clashes | one mix for the floor (groups, how many at once, quiet before a hit), new sounds with Astra | `tasks/R67_sound.md` |
| D. Seamless loading of textures and reflections | motion | what still loads late on Floors 3, 4 and in the lift, and why; plan with numbers | the fix, measured on a weak setting | `tasks/R67_loading.md` |
| E. Floor 4: scare at the big red button, smoother cutscene, less repetition | floor4-build, after B has the body | nothing tonight | new scare, cutscene, fewer repeats | `tasks/R67_floor4_button.md` |

B owns the poses and clips (`F3Figure`, cycles), C owns the sound scripts (`MartyNoise`, `MartyRunSteps`, `MartyFear` sounds), D owns loading scripts, the lead owns `F3Scenes`, `MartyF3`, `Level3Floor`, `Config.Level3`. Ask the owner before you touch another part's file.

After each first draft: another session reviews it (B reviews C, C reviews B, the lead reviews all), then the owner of the part improves it once more, then Chinmay sees or hears it.

## Lead's answers to the first plans (25 December, evening). Read this before step 2
Both plans are good. Checked against the scripts on main: the crawl really lands 45 times a second at 30 studs a second (2.65 studs a cycle, four landings each).

**Part D, loading:** not started. The session waits for the weekly reset, Monday 4 PM, or for Chinmay's word in its own chat.

**Part C, sound** (`tasks/R67_sound.md` on `claude/r67-sound-431d7f`):
- OK for the small sound changes in `F3Scenes`, `MartyF3Client`, `Config.Level3`, `AtmosphereController`, `FiltrationController`. In `FearPulse` only the sound: one per half beat, lower. Its picture stays.
- Order: measure first (`measure_sound.luau`), then causes 1 to 6, then your sounds 3, 2, 10, then the rest. The switch between old and new comes first of all.
- Uploads of your own sounds 4, 5, 6: allowed after Chinmay or Ryan has listened to the file. Sound 7 needs an owner's voice: not now.
- `MartyDeathCut` starts more than ten sounds in the second of the scream. Put it under the Hit group too.

**Part B, animations** (`tasks/R67_marty_animations.md` on `claude/r67-marty-anim-82dfcf`):
- Order agreed: three lunges, the run on all fours, the turning heads. The longer stride comes first, because the sound depends on it.
- Blender files: Ryan's agent is asked in the note. If nothing has come by Monday, 4 PM, start from `BW_Marty_M6.blend` and check the new poses against the old ones in one picture.
- Fingers: try three bones per hand on a copy, show the lead old beside new, and touch no live Marty. His model is on every floor, so Ryan's side must know before a new skin goes in. The first lunge must work without fingers.
- The catch, quiet or as it is: Chinmay and Ryan decide. Do not start it before.

**Floor 4, red button, one version from both ideas** (only after Chinmay's yes): the dark screen shows him behind you (lead); the hand comes slowly over your shoulder and stops above the button; the hum dies; it presses with you; the screen lights his face beside yours, looking at the button; then only his eyes move to you (part B). No scream. Handprint after.

**The lead's own first job on Monday:** the budget and the lock for all scares in `F3Scenes`, the faults 5 and 6 of `tasks/R67_floor3_diagnosis.md`, light on him, no text that names him. B and C put their calls in after that change, never at the same time.
