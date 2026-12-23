"""R56: verdicts per distinct prop -> objects.md. Verdicts come from the captures of 22 Dec 19:24-19:31 (Game v1809, before Ryan's swap)."""
import json, os, re, csv, collections

H = os.path.dirname(os.path.abspath(__file__))
V = {}


def put(v, why, ref, bar, *ids):
    for i in ids:
        V[i] = (v, why, ref, bar)


# job machines (Ryan's section C)
put("replace", "Front reads (three big dials); the back is one blank slab seen from the south door, the dials face one way, prompt text covers a dial", 3, "L2 M4", "MainControlDesk", "ConsoleVisual", "F4DialConsole", "BW30Visual", "ConsoleKeyboard")
put("replace", "Order strip is five saturated flat squares, slots read as black tangles, no numbers on the levers", 6, "M4 G2", "BreakerBank", "CabinetVisual", "LeverPanel", "Display", "Lever1_Red", "Lever2_Yellow", "Lever3_Green", "Lever4_Blue", "Lever5_White")
put("replace", "White box with four rubbery saturated cables, no terminals or labels, glare on the back plate, no own map", 6, "M3 M4", "WirePanel", "BW32Visual")
put("replace", "Flat black pedestal, modern shell text (node4:~$) in a 1970s works, blue flood light", 1, "L1 L5 M4", "UploadTerminal")
put("replace", "Plain box, printed scale wraps onto two lines, flat yellow glow", 3, "M2 M4", "RadioSet")
put("replace", "Block table, thin sign on two posts, one flat red disc: the weakest model on the most important spot. Keep the READY / ONLINE / OFFLINE words", 3, "L2 M2 M4", "RebootConsole")
put("replace", "Orange hazard blocks and a cyan lamp read as an arcade door", 6, "L5 M4", "ServerDoor", "ServerDoorFrame")
put("replace", "Small dark box in shadow beside the door, hard to find", 6, "G2 M4", "CardReader", "ReaderVisual")
# wrong room: good models that must move or go
put("remove", "Good tank, but it fills the Supervisor's Office. An office needs a desk, files and a window", 7, "L1", "F4SectionalTank")
put("remove", "Process equipment in the Records Office. Reuse the model in the Core Room or Store", 7, "L1", "F4ChlorineRack", "F4Header", "F4Analyser", "F4GaugeBoard", "F4SampleBench")
put("remove", "Process equipment in the Monitoring Room", 7, "L1", "F4UVReactor", "F4HoseReel")
put("remove", "Rust-red riser and clean pipes stand in front of the Break Room wall", 7, "L1", "F4PipeRiser")
put("fix", "Good model. Move it next to the dosing equipment, or give the Store a reason for a pump", 7, "L1", "F4EndSuctionPump", "F4Eyewash")
put("fix", "Two plain white barrels: add fill lines, hose, bund and a printed label", 1, "M4 L1", "F4ChemDosing")
# weak or unfinished
put("replace", "Plain pale slab closes the aisle end, no vents, badge or cable entry", 1, "M4 L4", "F4ServerRack")
put("replace", "Plain white box", 1, "M4", "F4DiskCabinet")
put("fix", "Tape cabinet with an empty black window: put reels in it and let them turn", 1, "M4 L8", "F4TapeDrive")
put("fix", "Good casings. Bars are bright cyan and green stock charts: dim to one phosphor colour, name real meters", 3, "L5", "F4CRTBank", "Brackets_F4CRTBank")
put("replace", "Blank flat sheets with no print: no paper on the floor can be read", 1, "M3 M4", "F4PaperSheets", "F4PaperBalls")
put("replace", "Plain cardboard blocks, no own map", 2, "M3 M4", "RV2_ArchiveStack", "RV2_SackPallet")
put("fix", "Good shape, no own map", 5, "M3", "RV2_Gantry")
put("fix", "Good layout, no own map, 19,756 triangles", 3, "M3 M6", "RF_BlenderKitchen")
put("fix", "Good frame, flat black mattress: cloth folds, stains, a blanket", 1, "M4", "F4BunkBed", "F4Cot")
put("fix", "Texture 120 to 140 px/stud next to 240+ neighbours: rebake", 2, "M6", "F4Lockers", "F4StackChair", "StoresShelving", "CrateStack", "Crate_steel", "MotorOnStand", "FilingCabinet")
put("fix", "Good. Red and green binders too saturated for a 1962 works", 2, "L6", "F4BinderShelf")
put("fix", "Yellow desk with 40 lamps that never change: a few lit, tied to the jobs", 3, "L8", "F4OperatorConsole")
put("fix", "Strong drum, unlit until the last seconds of the floor: light it from arrival", 7, "L5", "MainCore", "CoreRoom")
put("fix", "Plain grille, same as every other vent: the escape route needs a used look (scratches, one missing screw)", 6, "M4 G2", "EndA", "EndB", "VentCover", "VentGrate")
put("fix", "Bare opening with no leaf, closer or kick plate", 6, "M4", "DoorFrame")
put("fix", "Cream and mildew plaster repeats one blotch, coarse close up", 1, "M4 L6", "Bay_0", "Bay_4", "Bay__2", "Bay__8", "WallModules", "ConcreteBay")
put("fix", "Reads well; strip and baskets repeat every bay at one brightness", 4, "L5 L6", "CornerFill", "FloorCeilingModules")
put("fix", "Long runs at 122 px/stud, 54,456 triangles in each hall", 5, "M6", "SpineNorth", "SpineSouth", "WestCorridor", "ServerRoom")
put("fix", "Barrier stands free in the hall with nothing broken behind it: put a real fault there", 5, "L1", "RepairBarrier")
# keep, with the capture as proof
put("keep", "Clear silhouette, bevels, wear, right place", 5, "", "F4CableDrum", "F4Compressor", "F4DrumRack", "F4IBC", "F4MCC", "F4VerticalPump", "F4PressureFilter", "DistributionCubicle", "ScaffoldTower", "Stepladder", "GasCylinders", "MaintenanceCart")
put("keep", "Reads as real plant at 2 to 6 studs", 1, "", "F4BatteryRack", "F4AirHandler", "F4AirReceiver", "F4Actuator", "F4Backflow", "F4TerminalFrame", "F4UPSCabinet", "F4Lockout", "F4ChartCabinet", "F4FilterUnit")
put("keep", "Fits the room, good detail", 2, "", "F4PartsShelf", "F4Workbench", "F4NoticeBoard", "InspectionBoard", "WorkOrderShelf", "F4OfficeDesk", "Workstation", "F4WaterCooler", "F4BreakTable", "F4WaterJugs", "F4SwivelChair")
put("not judged", "Drew plain white in Studio though a map is assigned: check that it loads, then judge", 2, "M3", "CableReel", "Service_MechanicalBench")
put("not judged", "Floor drew plain white (BW4_CheckerLino): check that the map loads, then judge", 3, "M3 L6", "Bay_6", "Bay_7", "BreakRoom")

tx = collections.defaultdict(list)
for r in csv.DictReader(open(os.path.join(H, "texel.csv"), encoding="utf-8"), delimiter="|"):
    tx[r["mesh"]].append(r)
views = json.load(open(os.path.join(H, "views.json"), encoding="utf-8"))
rows, cnt = [], collections.Counter()
for x in views:
    if "path" not in x:
        print("no view data:", x)
        continue
    i = x["id"]
    k = i if i in V else re.sub(r"_?\d+$", "", i)
    v, why, ref, bar = V.get(k, ("not judged", "View missed the object or shows it too small: reshoot", "", ""))
    px = [float(r["px_per_stud"]) for m in x.get("mesh") or [] for r in tx.get(m, []) if re.match(r"^[\d.]+$", r["px_per_stud"] or "")]
    p = x["path"].replace("Level4.", "", 1)
    room = p.split(".")[1] if "." in p else p
    rows.append((room, i, v, why, f"ref_{ref}" if ref else "", f"{min(px):.0f} to {max(px):.0f}" if px else "not measured", "mesh" if x.get("mesh") else "block", bar, p, x.get("n", "")))
    cnt[v] += 1
rows.sort(key=lambda r: (r[2], r[0], r[1]))
with open(os.path.join(H, "objects.md"), "w", encoding="utf-8") as f:
    f.write("# Floor 4 objects: one row per distinct prop\n\nPaths start at `Workspace.BlackwaterAuthoring.Level4`. Captures: `props/<object>.jpg`, taken 22 December 19:24 to 19:31, Game v1809, before the model swap. px/stud = lowest to highest over the prop's meshes. Every prop here is the old model.\n\n")
    f.write(", ".join(f"{k}: {n}" for k, n in cnt.items()))
    f.write("\n\n| Verdict | Object | Room | Copies | Why | Ref | px/stud | Built from | Bar line failed | Path |\n|---|---|---|---|---|---|---|---|---|---|\n")
    for r in rows:
        f.write(f"| {r[2]} | {r[1]} | {r[0]} | {r[9]} | {r[3]} | {r[4]} | {r[5]} | {r[6]} | {r[7]} | `{r[8]}` |\n")
print(cnt)
ids = {r[1] for r in rows} | {re.sub(r"_?\d+$", "", r[1]) for r in rows}
print("verdict ids without a view:", [k for k in V if k not in ids])
print("not judged:", " ".join(r[1] for r in rows if r[2] == "not judged"))
