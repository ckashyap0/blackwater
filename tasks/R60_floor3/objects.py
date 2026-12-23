"""R60: one verdict per kind of prop on Floor 3 -> objects.md. Judged 23 Dec from the Blender rebuild (props/*.jpg, sheets/pr_*.jpg), v1873. Not seen in game light.
python tasks/R60_floor3/objects.py <dir>"""
import json, os, re, sys, collections
S = sys.argv[1]; H = os.path.dirname(os.path.abspath(__file__))
V = {}


def put(v, why, bar, plan, ids):
    for i in ids.split():
        V[i] = (v, why, bar, plan)


GRID = "Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs"
put("keep", "Period lab instrument, own baked map, reads at once", "", "", "R45_Balance R45_BuretteStand R45_CandleTurbidimeter R45_ChartRecorder R45_ColonyCounter R45_Comparator R45_Incubator R45_Ledger R45_Microscope R45_NesslerRack R45_ReagentShelf R45_Sterilizer F3JarTester")
put("keep", "Clear machine, right for a treatment works", "", "", "F3Chlorinator F3ControlCab F3BigPump BackwashPump F3BackwashPump F3PlatePress F3ActValve F3ValveTree F3TonCylinders F3OpConsole F3MCC F3DosingSkid")
put("keep", "Good working prop, right scale", "", "", "F3Workbench F3Lockers F3ToolChest F3DrumDolly F3ChemShelf F3BinShelf F3SparesRack F3Scaffold F3StepLadder F3Gantry F3JibCrane F3CableDrum F3PalletSacks F3PalletJack F3Drum F3DrumRack F3OfficeDesk F3GlassCabinet F3LabBench F3FloorScale F3BundTray F3Bollard F3HideTable F3BatteryRack F3SampleBottle F3SampleSink")
put("keep", "Good light or safety fitting", "", "", "EmergencyLight_ConcN EmergencyLight_DosN EmergencyLight_FanN EmergencyLight_LabN EmergencyLight_OffS EmergencyLight_Pump EmergencyLight_Store EmergencyLamp FanWorkLamp F3WallLamp F3WorkLamp WorkLamps F3HighBay C F H HB FireExtinguisher F3SafetyShower EyewashStation_Dosing EyewashStation_Lab BW3_BulbCage BoothBulbCage F3LureSwitchModel")
put("keep", "Pipes and steel join up, with flanges and hangers", "", "", "F3PipeRack F3RailBed F3RailMezzE F3RailMezzW F3RailPit RackRun Pipes Links Outlet OverheadRun PumpDischarge PumpSuction LanePipes TankFill TankVent VesselTop StoreTankTop StoreVesselTop ValveTreeRiser F3CableTray CableTrays Trays F3TrenchGrate Bund Drop")
put("keep", "Story prop with its own map", "", "", "Clocks RosterBoard MartysRadio MartysTorch BypassKey PlantRemembers")
put("keep", "Works as the crawl entrance: louvre, frame, screws", "", "", "EndA EndB Bulkhead WallSleeve Hangers")
put("fix", GRID, "M4", "E1", "F3BulkTank F3ChemTank F3DayTank F3TreatVessel F3PressureVessel F3HorizTank F3Silo F3Scrubber F3MixTank F3Evaporator F3PolymerUnit F3Compressor F3IBC F3Skip F3Transformer F3BeltPress F3AirHandler F3CentrifugalFan F3Blower F3DuctSilencer F3DamperSection F3FilterBank F3SludgeScrew F3PartsWasher F3SpillBin F3SpillKit F3DosingPumpSkid F3FumeHood F3LabFridge F3CoolingCoil")
put("fix", "Good shape, far too many triangles for a repeated small part", "R3", "E5", "HangerClamp HangerPlate ScrubberDuct F3CarboyRack")
put("fix", "Rust blotches on a plastic crate", "M4", "E1", "F3BottleCrate")
put("fix", "Drum with no hose on it", "M1", "E4", "F3HoseReel")
put("fix", "Flat bar blades without twist, 81 px per stud: the hero of the fan room", "M2 M6", "E3", "FanHousing FanRotor")
put("fix", "Right wheel, wrong side: it faces the basin wall behind its own post", "G2 G3", "B4", "BedWheel BypassWheelModel DosingWheel")
put("fix", "Eight copies of one grey electrical cabinet. Nothing says a person fits in, and it matches the UPS and control cabinets beside it", "G2", "E4", "Closet_Concourse Closet_FanRoom Closet_HallW Closet_Lab Closet_Mezz Closet_Office Closet_Pumps Closet_Store")
put("fix", "Louvre wears rust in a grid", "M4", "E1", "F3LouvreVent F3JunctionBox")
put("replace", "Plain post with a cap. A filter operating pedestal has a gearbox, a rising spindle, a position scale and a name plate", "M1 M4", "B4", "BedStand BypassStandModel")
put("replace", "Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows", "L1 L2", "B5", "Gauge GaugeBreaker GaugeDosing GaugeFan GaugeHeader GaugeWheel GaugeWheelPost GaugeDosingPost GaugeWheelBracket GaugeFanBracket GaugeDosingBracket GaugeF4Bracket GaugeHeaderBracket")
put("replace", "Plain grey block with a pink cube on top: the machine the player starts", "L2 M1", "E3", "FanStarter FanPilot")
put("replace", "White panel with five typed lines. The period answer is a lamp panel that shows each filter's state", "L1", "C2", "BedBoard")
put("replace", "Laboratory sink on legs, no pipe in, no drain out. A works sample point is a row of labelled taps over a trough", "L1 L3", "B3", "SampleSink")
put("replace", "Grey box with one black disc. This is the pump half of the final job", "L1 M4", "D2", "HeaderConsole HeaderMonitor PumpLever")
put("replace", "Board of 1.6 studs with one white peg, for the key the whole floor waits on", "G2", "D2", "KeyHook F3KeyHook")
put("replace", "Kiosk with a flat screen and a keypad, for a job dated 1974", "L1", "C1", "F3Analyser")
put("replace", "Meant as a telephone, reads as a black screen on a pole. No handset", "M1", "E4", "F3WallPhone")
put("replace", "Yellow post with an unclear head, blank plate above", "M1 M4", "E4", "F3EyewashWall")
put("replace", "Three dials without faces", "M4 L8", "E4", "F3GaugeBoard")
put("replace", "Plain blocks with a spangle pattern far too large", "L2 M4", "E4", "Duct DuctRiser DuctRun DuctGrille DuctBand DuctCollar")
put("replace", "Rusted sheet with large text. The sign proposal R59 already covers it", "L1", "F1", "Sign_Dosing Sign_FanRoom Sign_Lab Sign_Office Sign_PumpRoom Sign_Store LabelPlate F3ZoneSign F3WallSign IdPlate Plaque_Level")
put("replace", "Hats built from blocks. Held: Ryan has a rail of his own waiting", "L2", "none", "HatRail")
put("replace", "Booth of seven slabs, concrete that reads as planks", "L2 M4", "D1", "BoothWallS_High BoothWallS_L BoothWallS_Low BoothWallS_R BoothWallW BoothWindow BoothWindowFrame BoothBulb")
put("replace", "Bare rod with a block foot for a work lamp", "L2", "E4", "Pole Base Bulb SwitchPost SwitchFoot")
put("remove", "Later technology than the story day of 4 March 1974 and the works of 1962", "L1", "E2", "F3RORack F3UVSkid F3VFDPanel F3UPSCabinet F3AnalyserRack F3Turbidimeter")
SKIP = "Stair|Gallery|^Outfit$|^Hair$|^Eyes$|^Skin$|FaceCards|HangerRod|TrayRod|FloorLine|WallCollar|RoofCollar|Spills|PitPilot|Cap$"
K = json.load(open(S + "/kinds.json"))
P = [json.loads(l) for l in open(S + "/parts.jsonl", encoding="utf-8")]
P = [r for r in P if r["t"] == "P" and r["tr"] < .9]
px = collections.defaultdict(list)
for l in open(H + "/texel.csv", encoding="utf-8").read().split("\n")[1:]:
    q = l.split("|")
    if q[4] != "0":
        px[q[7]].append(int(q[4]))
rows, miss, cnt = [], [], collections.Counter()
for k in K:
    n = k["name"]
    if k["group"] == "01" or re.search(SKIP, n):
        continue
    if n not in V:
        miss.append(n)
        continue
    pre = re.escape(k["path"].rsplit(".", 1)[0]) + r"\." + re.escape(n)
    L = [r for r in P if r["p"].startswith("0") or r["p"].startswith("1") or r["p"].startswith("V")]
    L = [r for r in L if re.search(r"\." + re.escape(n) + r"[_ ]?[A-Z]?\d*(\.|$)", r["p"])]
    leaf = collections.Counter(r["p"].rsplit(".", 1)[1] for r in L)
    copies = min(leaf.values()) if leaf else 1
    dens = [d for p, v in px.items() if re.search(r"\." + re.escape(n) + r"[_ ]?[A-Z]?\d*(\.|$)", p) for d in v]
    v, why, bar, plan = V[n]
    pic = "props/" + re.sub(r"[^\w-]", "", k["group"] + "_" + n) + ".jpg"
    rows.append((v, n, copies, k["path"], "mesh" if k["mesh_share"] > .8 else "mixed" if k["mesh_share"] > .1 else "blocks", f"{min(dens)} to {max(dens)}" if dens else "tiled material", why, bar, plan, pic))
    cnt[v] += 1
rows.sort(key=lambda r: (["replace", "remove", "fix", "keep"].index(r[0]), r[8], r[1]))
with open(H + "/objects.md", "w", encoding="utf-8") as f:
    f.write("# Floor 3: every kind of prop\n\nPaths start at `Workspace.BlackwaterAuthoring.Level3`. Judged on 23 December (Game v1873) from the Blender rebuild, not in game light. Sharpness is texture pixels per stud, lowest to highest. Copies are counted by part name and are approximate. The Plan column names the item in the action plan.\n\n")
    f.write("Kinds: " + ", ".join(f"{k} {n}" for k, n in cnt.items()) + f". Total {sum(cnt.values())}.\n\n| Verdict | Object | Copies | First path | Built from | px/stud | Why | Bar line | Plan | Picture |\n|---|---|---|---|---|---|---|---|---|---|\n")
    for r in rows:
        f.write("| " + " | ".join(("**%s**" % x if i == 0 else "`%s`" % x if i in (1, 3) else str(x)) for i, x in enumerate(r)) + " |\n")
print(dict(cnt), sum(cnt.values()), "without a verdict:", miss, "unused:", [i for i in V if i not in {k["name"] for k in K}])
