# R75 (Dec 27, Ryan): Floor 3, scares that find you, instant HIDE, hiding by the breakers, pump and fan models

Saved in Studio (Game place). NOT published. Lobby untouched.

**New modules** (`ReplicatedStorage.Game.Shared.Utilities`)
- `F3Ahead`: Cross, Lunge, Pass, Turn, Nearer, Beside, Echo, Steam, plus `Maul` (every "in your face" ending). None belongs to a place: each looks for a spot round what the player is doing (running / hands busy / looking back / standing).
- `F3Gone`: how he leaves. He sprints behind the nearest thing that hides him, or on into the dark; only when boxed in does the light fail for one breath. Replaces `GFX.Puff` on Floor 3.

**Director** (`F3Scenes.wild`, `F3Pacing`): the pick, the moment and the rest between are drawn every time. Rest 5-15 s, 11-27 s after a loud one, at most 26 a run. `Pool`, `Shower` and `Breaker` (the water ones) no longer play.

**Louder** (`MartyNoise.Hit`): three screams, a chopped layer and a low blow through one limiter (`MartyHitBus`). The peak does not go up; it is denser.

**Marty** (`Floors.MartyF3`): lab, Filter 4 and power hunts start on the next step (`Config.Level3.Hunts` .1). Telegraph 3 s (was 4). HIDE shows at once for every new hunt (`FiltrationController._freshHunt`).

**Hiding**: `HideTables.Table_BreakersW/E`, `Table_AisleW/E`, `HideSpots.Closet_NorthW`. Tables use Glide kinds `slide` / `slideout`.

**Models** (our own, Blender script `bw5_fan_pump_kit.py`, asset 130126217153434, kit `ServerStorage.ArtTools.R75_FanPumpKit`): wall fan, starter box, header hand pump (`04_Interactables.HeaderPumpSet`, lever, rod and needle move in `FiltrationController._Pump`).

**Multiplayer fix**: `FiltrationController` used to bind the floor at its first replicated piece; it now waits until parts stop arriving (`_Arrived`) and asks again for the pump and starter.

**Backups**: `ServerStorage.BackupR75` (Fan, HeaderConsole, PumpLever), `BW_ScriptBackups.BackupR75`.

**Checked**: Level3Checks 26/26 (one new). Watched in Play: Cross, Lunge, Pass, Turn, Nearer, Beside, the slide, fan start, pump, HIDE 0.15 s after the last breaker, his exit from a hunt. **Not tested**: two real players, phones, sound by ear.
