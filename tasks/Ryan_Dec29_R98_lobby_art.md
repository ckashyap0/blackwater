# R98 (Dec 29, Ryan): lobby art pass, black / white / gray

Lobby place only. Saved, NOT published.

- Look: 1930s hotel. Ryan's words: keep black, white and sometimes gray; "way less white" in the elevators, less white in
  general, a bit dark like before. Trim colour is 8F8B82, not white; gates and cabins are near black.
- 42 kinds of model from `art/r98` (`kit.py`, `kit2.py`, `geo.py`; `place.py` = positions and colours; `preview.py` renders
  the lobby in Blender). Plain Roblox materials, no textures. About 90k triangles of unique mesh, 310 placed meshes.
- In Studio: `LobbyEnvironment.Architecture.LobbyArt_R98`; the spinning wheel and shaft are inside `MachineHall.Hoist`
  (`Spokes`, `Axle`) so MachineController still turns them. Templates `ServerStorage.LobbyKit_R98`.
- The old block parts stay, invisible, as collision (attribute `R98T`). New meshes never collide.
- Imports arrive turned 180 degrees about Y: place with `* CFrame.Angles(0, pi, 0)`.
- Hidden: the ceiling pipes on the gallery wall (`Fixtures.CeilingPipes`), they cut through the new moulding.
- Not touched: the shaft house model in the glass case, the gallery's inside, the secret room, the view outside.
- Backup: `ServerStorage.BackupR98` (Architecture, Fixtures, Bay1-4, MachineHall, gallery Doorway).
- Checked in Studio play: looks, wheel, walking line into each lift, no errors. Not checked: phone frame rate, 4 players.

## R99 (same day, Ryan's notes)
- "Little white stripes" gone: the lines beside the floor counters and name plates, the lines on the ceiling beams, the
  stripes and wings on the clock. Trim is now 57554F everywhere (was 8F8B82).
- Lift backs: panelled wall behind each gate (`CabinBack`) with its own soft light, so the back reads.
- The replica in the glass case (`Fixtures.SiteModel`) is out, kept in `ServerStorage.BackupR99`.

## R100 (same day): no white lines, new yard outside
- Every `Ivory` line in the hall and the gallery is now the same near-black as its moulding (232327); the line under each
  lift name is off. Still light on purpose: clock marks, phone dials, key tags, sign text, lamps.
- Outside the windows: `Exterior.Yard_R100` (`art/r98/kit4.py`): 5 riveted tanks with winding stairs, water tower, brick wall
  with iron spikes, gate, street lamps, bare trees, pipe racks, 3 pump houses. Gray only; the cyan strips, rust and yellow
  rails are gone. 143 meshes, about 140k triangles placed, nothing collides (nobody can walk there).
- Backup: `ServerStorage.BackupR100` (the whole old Exterior). Templates `ServerStorage.LobbyYard_R100`.
