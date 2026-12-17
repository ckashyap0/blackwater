You are building a new Blender kit for BlackWater (Roblox co-op horror, a 1962 water treatment works) in this repo's `art/hq` pipeline. Read `art/hq/README.md`, the framework in `art/hq/framework/`, and the kits `art/hq/kits/f2_room2_clearwell_a.py` (tiling sets and their manifest entries) and `art/hq/kits/f2_room2_clearwell_b.py` (hero props) first, and follow their conventions exactly: geometry in metres, 0.3 m per stud, front -Y and up Z in Blender, `run_kit`, `surface(...)` for emissive and clear parts, manifest `mounting` notes, verify. Blender: "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup.

USAGE IS SHORT: work in the priority order below. Build, verify and review each group with `--only` as soon as it is written, so the delivery always holds finished props if you are stopped. Write `art/hq/out/room3/REPORT.md` after the first group and update it after each one.

## Task: kit `art/hq/kits/f2_room3_chlorine.py` (kit name F2_Room3_Chlorine), delivery `art/hq/out/room3`
Floor 2 Room 3 is the CHLORINE ROOM, 16 x 40 studs, floor at 0, ceiling at 18. It sits off the clearwell gallery behind a gas-tight door. You climb a landing and 6 steps of 0.5 up into it. Inside: two one-ton chlorine containers on weighing scales, the chlorinator cabinet, the gas isolator lever, PPE lockers, an emergency shower and the 1962 DO NOT ISOLATE notice. It is clean, tiled and institutional, and 60 years neglected: yellow-stained grout, crazed glaze, rust blooms at fixings, chlorine bleaching and green-yellow staining low on the walls. Quality bar: realistic PBR, bevelled edges with smooth shading, crisp texel density.

Group 1 (tiling sets: Roblox MaterialVariants, like kit A's TankWall/TankFloor/TankSoffit, each 1024, seamless, with StudsPerTile in the manifest):
1. `ChlorTile`: white glazed 6-inch wall tiles (0.5 stud), thin grout lines stained yellow, some crazing, a few chipped tiles, faint drips. Tile period 8 x 8 studs.
2. `ChlorDado`: one row of dark green glazed bullnose tiles over a brown glazed skirting (the band that runs at the bottom of the tiled walls). Tile it along X only (1 stud tall strip; give UVs and StudsPerTile so a 1-tall Part shows it once).
3. `QuarryFloor`: red 9-inch quarry floor tiles (0.75 stud), worn smooth on the walk lines, white chlorine bloom in the joints, a drain-fall stain. Period 9 x 9.
4. `CreamPaint`: cream gloss paint on plaster for the walls above the tiles and the ceiling. Faint water marks, flaking at a few spots. Period 12 x 12.

Group 2 (the gameplay props):
5. `ChlorContainer`: a one-ton chlorine container lying on its side: steel drum 2.6 diameter x 6.8 long with dished, forged ends (the chime rims proud), two valves at one end under a removable valve hood. The paint is faded yellow with a stencilled band (no real brand). Origin at its bottom centre; front -Y = the valve end.
6. `CylinderValve`: the valve + yoke clamp + flexible copper pigtail on the valve end of the container, as its own small mesh (Roblox targets it). Origin at the valve centre; report its offset from the container origin when mounted on the upper valve.
7. `ContainerScale`: the platform weighing scale both containers lie on: a steel frame 3.6 wide x 8 long x 0.6 tall with two cradle trunnion rollers per container and a beam-scale head (a cast column 4 tall with a sliding-poise beam) at one end. Origin at the floor centre of the platform, front -Y.
8. `IsolatorLever`: a wall-mounted gas isolator: a cast quadrant plate with OPEN/SHUT positions on a pipe tee in the chlorine header, and a pivot boss. `IsolatorHandle`: the red lever handle as its own mesh, its origin ON the pivot axis (Roblox rotates it about that axis; report the axis direction). The handle sits UP (open).
9. `Chlorinator`: a 1960s vacuum chlorinator cabinet: cream steel cabinet 3 wide x 6 tall x 1.5 deep on legs, a glass rotameter tube with a float (`surface(clear=...)`), two small gauges with blank faces, a feed-rate knob, piping out of the top. No brand names. Origin at the floor centre of its back, front -Y.
10. `GasDetector`: a wall detector unit 1.2 x 1.6: an analogue meter with a blank face (Roblox draws the 0.0 ppm text), a green lamp and a red lamp (separate `GasDetector_Green` and `GasDetector_Red` meshes with `surface(emissive=...)`, green lit, red unlit tint), and a sampling tube down to 1 above the floor. Origin on the wall plane at the unit's bottom centre.
11. `NoticeFrame`: a black-framed glazed notice 1.6 x 2.2: blank aged paper (Roblox draws the text), glass `surface(clear=...)`, rust at the screws. Origin on the wall plane at the frame's bottom centre.

Group 3 (dressing):
12. `PPELocker`: a double steel locker 2.4 wide x 6 tall x 1.5 deep in grey-green enamel, louvres, a name card slot, dents. `PPELockerDoor`: its right door as its own mesh, hinged, standing ajar about 35 degrees, origin on the hinge axis at the bottom.
13. `EmergencyShower`: a galvanised pipe-frame deluge shower 7.5 tall: floor flange, riser, a deluge head on an arm, a triangular pull handle on a rod, a green drench sign plate (blank, Roblox draws text), and a floor drain grate under it. Origin at the floor under the riser.
14. `WellGlassLamp`: a 1960s vapour-proof well-glass ceiling lamp: cast-aluminium gear housing with conduit entry, a ribbed glass well (`surface(emissive=..., clear=...)`, warm white) and a wire guard. Origin at the ceiling mount centre, hanging -Z.
15. `ChlorHeader`: the chlorine header pipe run as straight 10-long steel pipe (0.35 diameter) on wall brackets every 4 (bracket arms 0.4 off the wall), plus `ChlorHeaderElbow` (90 degrees). Origin on the wall plane at the run's centre / the elbow's corner.
16. `ExtractGrille`: a low-level extract louvre (chlorine is heavier than air) 2.4 x 1.2 in the wall, with a cast frame, bird mesh and a hinged flap. Origin on the wall plane at the bottom centre.
17. `GasMask`: a 1960s canister gas mask hanging on a hook (rubber face, glass eyepieces dark, canister). Origin at the hook on the wall plane.

Rules:
- New file only for the kit. Keep framework edits minimal and backwards-compatible. If you change the framework, rebuild kit A with `--layout-from` and run `compare.py` to prove it is unchanged.
- Build to `art/hq/out/room3`. Run `verify.py` on it and fix every failure. Keep `art/hq/out/room3/REPORT.md` current with, per prop: tris, visible px/stud (min/median), texture sets and sizes, origins, emissive/clear settings, anything not done.
- Look at your own review renders and fix what looks wrong: floating parts, gaps, faceted round tubes, stretched or blurry maps, tiling seams.
- Do NOT commit; I review and commit. Do not run StyLua anywhere. Do not touch Luau files, `BW28_*` work or anything outside `art/hq`.
- Textures are made in Blender (procedural surfaces and bakes in the pipeline). No downloaded images or assets. No network.
- Text: Arial-like as in the other kits (only OPEN/SHUT on the isolator quadrant and the container stencil band).
- When done, finish with a short summary: files changed, delivery path, verify result, open issues.
