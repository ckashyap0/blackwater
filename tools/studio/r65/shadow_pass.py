"""Calm frame reading for the shadow test: switch once, wait 12 s, visit all six spots, then the next state.
Why: a switched CastShadow makes the engine redraw shadows for some seconds, so readings right after it are too high.
Order with, without, only nolamp off, with. shadow_pass.py [level]   Playtest only, on this screen only."""
import re,sys,time
src=open('tools/studio/r65/shadow_ab.py',encoding='utf-8').read()
sys.argv=['x','C:/Users/chinm/Downloads/BlackWaterModels/R65_shadow',sys.argv[1] if len(sys.argv)>1 else 'asis']
exec(src[:src.index('rows=[]')])
if levels[0]!='asis': lua('Client','settings().Rendering.QualityLevel=Enum.QualityLevel.Level%02d return 1'%int(levels[0]))
S='for _,d in _G.R65S.list do if d.CastShadow~=%s then d.CastShadow=%s end end for _,d in _G.R65S.nolamp do if d.CastShadow~=%s then d.CastShadow=%s end end return 1'
T={n:[] for n in SPOTS}
try:
    for name,a,c in (('with','true','true'),('without','false','true'),('nolamp off','true','false'),('with again','true','true')):
        lua('Client',S%(a,a,c,c));time.sleep(12);b0=bake()
        for n,(e,l) in SPOTS.items():
            lua('Server',"local ch=game.Players:GetPlayers()[1].Character ch:PivotTo(CFrame.lookAt(Vector3.new(%f,24,%f),Vector3.new(%f,24,%f))) return 1"%(e[0],e[2],l[0],l[2]))
            lua('Client','_G.R65S.cam=CFrame.lookAt(Vector3.new(%f,%f,%f),Vector3.new(%f,%f,%f)) task.wait(5) return 1'%(*e,*l))
            T[n].append((name,lua('Client',READ)))
        print(name,'BAKE' if b0 or bake() else 'no bake',flush=True)
    print('ms | fps | draws | tri M | shadow draws | shadow tri M')
    for n in T:
        print(n)
        for k,v in T[n]: print('  %-11s %s'%(k,v))
finally:
    lua('Client',"for _,d in _G.R65S.list do d.CastShadow=true end for _,d in _G.R65S.nolamp do d.CastShadow=true end _G.R65S.cam=nil game:GetService('RunService'):UnbindFromRenderStep('R65S') return 1");b.close()
