# Pipe inspection tools | 22 December

Offline part 1 complete against 45caa13. Both Studio bridges were empty. No fresh fetch status, part verdict, instance overlap or new capture is claimed.

The client manifest cannot explain the Edit failure. Level2 lists blue colour and normal but omits roughness. The historical grey wear suffixes were 204, 163, 152, 155 and 318 on BW5_Wear_BW5_P_PaintGrey. Verify them against the next snapshot before assuming any shared impact.

## Next Edit session

Run from the repository when Game is open in Edit, with no other inspection in progress.

```powershell
python tools/studio/studio_bridge.py luau tasks/R53_pipe_snapshot.luau --place Game --dm Edit | Out-File -Encoding utf8 tasks/R53_pipe_snapshot.json
python tasks/R53_pipe_manifest.py tasks/R53_pipe_snapshot.json
python tasks/R53_pipe_clearance.py tasks/R53_pipe_snapshot.json
```

Check for a single complete JSON object first. A missing area reports −1. The probe records place, version, lighting, all matching normal variants and duplicate names, and groups by area, geometry type, material, tint, variant and surface override. It reads cached status once per distinct ID. None can mean no request yet. Only Failure establishes a failed fetch. Check missing, duplicate and mismatched materials before attributing the pale look to maps. No preloads are initiated.

The snapshot includes capture time in UTC. Treat place version as the session's opening version. The latest save documented here is Game v1754 in R55_yard.md. Record any newer save alongside the capture. Both tools reject count discrepancies and missing areas. Coordinates use five decimal places. Check the skipped counts by area, particularly the unsupported RailMitre90__Galv mesh 115899548844975 in TankFill.

The first clearance check missed a straight tee because all its sample points lay on boundaries. The corrected tool maximises the smaller of both finite-cylinder margins and checks the resulting point against each solid. For bends it also samples inside the swept tube and refines locally. Shallow contacts may still be missed. Results below the 0.001 stud tolerance are excluded.

Inspect results in descending interior margin order. The margin measures how far a common interior point sits from the nearer boundary. The axis figure compares centreline separation to the sum of radii. Neither is a correction distance. Coaxial sockets, collars and flanges appear separately as expected joints. Paths have snapshot-local indices. Visually verify mesh holes, intended joints and non-pipe cylinders before drawing conclusions.

[Shot plan](R53_hallrack/shots.json) has two measured cameras and six placeholders. Fill the null fields with verified walkable views before using the shots command. Choose a normal approach and a grazing-angle view in BigPlant, Entry and HallFill2. Reuse the Grey and Blue coordinates in coordinated Play before choosing a material change.

## Verification

Selene returned zero errors and warnings for the probe. `python -B tasks/R53_pipe_test.py` passed 16 geometric cases, including the tee and its rotation at 0.25 studs of interior margin. With seed 5311, a 25 × 25 × 25 grid in each nonempty bounding-box intersection found 30 overlaps among 80 random cylinder pairs. All 30 were detected. Both tools rejected a truncated pipe list and an absent area. Mock coverage includes None, Failure, a calculated material mismatch, changed ID, missing variants, Level2 and flange depth. The offline tools use Python, NumPy and SciPy. Studio execution, permissions and real geometry remain unverified. No production edits.
