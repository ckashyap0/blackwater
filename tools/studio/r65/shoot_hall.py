"""Pictures of the lift room, head house and gatehouse stall in a running playtest. Needs the Studio turn, and Play already started by us.
python tools/studio/r65/shoot_hall.py <outdir> [room|grey] [level] [spots]
room: 23 spots through the building. grey: 17 spots on the five new models, the game's own light only, at graphics level [level].
A level change writes Studio's SAVED graphics setting: end with level auto and read SavedQualityLevel back in Edit, else set it by hand (Esc, Settings, Graphics Mode).
Cameras are written in Edit coordinates. The yard stands somewhere else in Play, so the shift is read from SH_BenchWood.
Two pictures a spot: the game's own light, then a weak lamp at the camera (only to see shapes). Changes nothing that lasts."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import studio_bridge as B
BENCH = (30.0, 104.3, -52.1)  # SH_BenchWood in Edit
SHOTS = [("01_door", (0, 107.5, -60), (0, 108, -20)), ("02_west", (-6, 107.5, -34), (-25, 105, -30)), ("03_east", (12, 107.5, -34), (36, 105, -30)),
         ("04_bench", (22, 107, -45), (30, 105, -52)), ("05_drums", (-14, 107, -27), (-24, 104.5, -27)), ("06_gauges", (-12, 107, -45), (-12, 106.5, -53)),
         ("07_desk_shelf", (-18, 107, -43), (-20, 105, -53)), ("08_lockers_hose", (18, 107, -42), (19, 106, -52)), ("09_lockout_tote", (-16, 107, -15), (-25, 105.5, -15)),
         ("10_dosing", (26, 107, -22), (33, 104.5, -14)), ("11_samplebench", (24, 107, -21), (27, 105, -13)), ("12_crane", (-10, 106, -48), (12, 118, -34)),
         ("13_doorframe", (-3, 107, -46), (-9, 106, -54)), ("14_headhouse", (0, 107, -14), (0, 110, 20)),
         ("15_hh_west", (0, 107, -5), (-22, 105, 14)), ("16_hh_east", (0, 107, -5), (22, 105, 14)), ("17_hh_up", (0, 107, 0), (0, 150, 9)), ("18_sump", (-15, 107, 4), (-22.5, 102.5, 11)),
         ("19_stall", (-4.6, 107.3, -377), (-12, 105.8, -377)), ("20_stall_left", (-6, 107.6, -375.6), (-12, 105.4, -380)), ("21_stall_right", (-6, 107.6, -378.4), (-12, 105.4, -374)),
         ("22_stall_desk", (-8.9, 107.6, -377), (-11.5, 105.2, -377)), ("23_stall_wall", (-9.2, 107.4, -377), (-15.3, 107.2, -377))]
GREY = [("g01_entrance", (1.5, 108.5, -51), (1.5, 110.5, -10)), ("g02_west", (6, 107.5, -46), (-24, 106, -26)), ("g03_east", (6, 107.5, -30), (30, 106, -51)),
        ("g04_bench8", (27, 107.4, -44), (30, 105, -52)), ("g04b_bench_clear", (24.2, 107.4, -49.6), (30, 105, -52)), ("g04c_bench_front", (28.6, 107.4, -48.6), (30.2, 105.2, -52)), ("g04d_bench_low", (32.8, 105.6, -49.4), (30, 105.4, -52)), ("g05_vice3", (33.6, 107.2, -48.4), (31.4, 105.4, -52)), ("g06_rack8", (-15.4, 107.4, -29), (-23.8, 104.6, -27)),
        ("g07_saddle", (-18.6, 104.4, -23.6), (-24, 105.3, -27)), ("g08_board4", (-20.6, 107.5, -22.6), (-25.2, 108.2, -24)), ("g09_lamp", (9.4, 107.4, -43.6), (12, 118.2, -40)),
        ("g10_lamp_near", (10.6, 113.6, -42), (12, 118.0, -40)), ("g11_crane", (-1, 107.4, -49), (12, 118.4, -35.4)), ("g12_joint", (-7.5, 109.5, -40.5), (-4, 117.2, -36)),
        ("p1_drums_far", (1.5, 107.4, -51), (-23.6, 104.8, -27)), ("p2_drums_mid", (1.5, 107.4, -36), (-23.6, 104.8, -27)), ("p3_drums_lift", (1.5, 107.4, -22), (-23.6, 104.8, -27)),  # on the way in: white patches on metal
        ("p4_bench_mid", (1.5, 107.4, -40), (30, 105.2, -52)), ("p5_bench_lift", (3, 107.4, -24), (30, 105.2, -52))]
SETUP = """local b for _,d in workspace.Runtime:GetDescendants() do if d.Name=='SH_BenchWood' and d:IsA('BasePart') then b=d break end end
if not b then return 'no hall' end
local v=workspace:FindFirstChild('R65Cam') or Instance.new('CFrameValue') v.Name='R65Cam' v.Parent=workspace
local a=workspace:FindFirstChild('R65Lamp') or Instance.new('Part') a.Name='R65Lamp' a.Anchored=true a.CanCollide=false a.CanQuery=false a.Transparency=1 a.Size=Vector3.one a.Parent=workspace
local l=a:FindFirstChild('L') or Instance.new('SpotLight') l.Name='L' l.Face=Enum.NormalId.Front l.Angle=100 l.Range=45 l.Brightness=1.2 l.Shadows=false l.Enabled=false l.Parent=a
game:GetService('RunService'):BindToRenderStep('R65Cam',Enum.RenderPriority.Last.Value+50,function() workspace.CurrentCamera.CFrame=v.Value a.CFrame=v.Value*CFrame.new(0,2,0) end)
local p=b.Position return string.format('%.3f,%.3f,%.3f',p.X,p.Y,p.Z)"""
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
only = [q for v in sys.argv[4:] for q in v.split(",")]                                            # fourth word: only these spots, by the start of their names
grey = len(sys.argv) > 2 and sys.argv[2] == "grey"; level = sys.argv[3] if len(sys.argv) > 3 else None
b = B.Bridge(timeout=40); sid = b.studio_id("Game")
def lua(code): return str(b.tool("execute_luau", {"studio_id": sid, "datamodel_type": "Client", "code": code})[1])
here = lua(SETUP); print("bench in Play:", here, flush=True)
at = [float(q) for q in here.strip().strip('"').split(",")]; d = [at[i] - BENCH[i] for i in range(3)]
if level: print(lua("settings().Rendering.QualityLevel=Enum.QualityLevel.%s task.wait(2) return tostring(settings().Rendering.QualityLevel)" % ("Automatic" if level == "auto" else "Level%02d" % int(level))))
for name, c, t in (GREY if grey else SHOTS):
    if only and not any(name.startswith(q) for q in only): continue
    c, t = [c[i] + d[i] for i in range(3)], [t[i] + d[i] for i in range(3)]
    # the lamps only burn near a player, so the character comes along (raycast for the floor first)
    lua(f"""local c=Vector3.new({c[0]},{c[1]},{c[2]}) workspace.R65Cam.Value=CFrame.lookAt(c,Vector3.new({t[0]},{t[1]},{t[2]}))
local ch=game.Players.LocalPlayer.Character local w=c local ez={-12+d[2]} if math.abs(c.X-({d[0]}))<9 and c.Z>ez-3 and c.Z<ez+40 then w=Vector3.new(c.X,c.Y,ez-4) end   -- never inside the lift: a lone player there starts the ride and the yard goes away
local h=workspace:Raycast(w,Vector3.new(0,-12,0)) if ch and h then ch:PivotTo(CFrame.new(h.Position+Vector3.new(0,3.2,0))) end task.wait(.8) return 'ok'""")
    for tag, on in ((level or "game", "false"),) if grey else (("game", "false"), ("lamp", "true")):
        lua(f"workspace.R65Lamp.L.Enabled={on} task.wait(.25) return 'ok'")
        im = b.tool("screen_capture", {"studio_id": sid, "capture_id": f"{name}_{tag}", "datamodel_type": "Client"}, 30)[2]
        if im: open(os.path.join(out, f"{name}_{tag}.jpg"), "wb").write(im[0][1])
        else: print("no picture", name, tag, flush=True)
print(lua("game:GetService('RunService'):UnbindFromRenderStep('R65Cam') workspace.R65Cam:Destroy() workspace.R65Lamp:Destroy() return 'camera free'"))
b.close()
