# The quality bar, as used in R56 (IDs for the object table, room scores and plan)

Sources: vault `Attachments/QualityBar_2026-12-15` (ref_1 to ref_7), `tasks/Floor_quality_bar.md`, and Chinmay on 22 December (the bar for replacing is "pretty low").
Rule: keep = it would sit in the reference shots without standing out, with a capture to prove it. Unsure = replace.

| Ref | Shows | Compare with Floor 4's |
|---|---|---|
| ref_1 | Laundry: enamel machines, rounded edges, chips and stains, baskets, cloth pile, textured plaster, lino | cabinets, racks, kitchen, bins, walls |
| ref_2 | Black steel shelf with a bucket, towels and a box, stained double sink, plaster wall | shelving, archive stacks, lockers, sink |
| ref_3 | Kitchen: cooker knobs, kettle, tiles, fridge handles | consoles, dial desk, break room |
| ref_4 | Shelf in the dark, one light pool, hard shadows, painted block wall | halls after the blackout, shelves |
| ref_5 | Large worn concrete floor in raking light, long shadows | halls, core room floor |
| ref_6 | Light switch: thin plate, recesses, soft wall shading, white outline, prompt | switches, reader, breaker levers, prompts |
| ref_7 | Toilet: smooth curves, crisp tile grout, soft highlights | round shapes: drums, pipes, core drum |

**Look.** L1 purpose, worker and neglect readable in the props. L2 no block props within 10 studs of a player. L3 pipes run somewhere, supports every 8 to 12 studs. L4 big, medium and small layers. L5 practical light, warm pools, a light visible from every point, shadows on. L6 a sound bed and 2 or 3 spot sounds. L7 the water rules. L8 something moves.

**Models.** M1 real proportions. M2 bevels and smooth shading. M3 its own colour, normal and roughness maps. M4 believable wear. M5 contact shadow. M6 px/stud: 256 hero, 128 standard, 64 background. M7 nothing collides, floats or sinks. M8 cool dim grade, warm practicals.

**Play.** G1 every job a different physical action that fits the room, no verb twice in a row. G2 the next goal readable from the world. G3 no snags, doorways 8 studs or wider, no way to fall out or get stuck.

**Proof.** R1 fixed Play captures compared with the references. R2 a script finds gaps under .05 and overlaps under .1. R3 block parts against mesh parts per room. R4 a scripted walk, a full solo run, a 4-player run, phone controls. R5 a blind critic until it finds nothing major. R6 console clean, checks pass, next floor loads.

**Holes.** H1 solo. H2 2 to 4 players. H3 phone. H4 someone leaves. H5 failure and retry.

## How the outputs use it
- Object table columns: path, room, verdict, reason, closest ref, px/stud (measured), block or mesh, bar line failed, capture.
- Room score: each room against every L, M and G line: pass, fail or not verified, with the capture that proves it.
- Plan item: the bar line it fixes and the proof (R number) that closes it.
- px/stud = texture pixels x sqrt(UV area / surface area). It needs the mesh and the map size. If either can't be read, write "not measured", never a guess.
