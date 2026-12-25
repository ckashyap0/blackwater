# Playtest: frame readings on the current floor at light tiers 1-3, with and without the FocusEdge Highlight.
# frames.py <f3|f4|f5|yard> [seconds] [cases]. Marks a case BAKE when a blender.exe ran before or after it.
import sys,time,re,subprocess;sys.path.insert(0,'tools/studio');import studio_bridge as sb
fl=sys.argv[1];sec=sys.argv[2] if len(sys.argv)>2 else '4'
cases=sys.argv[3].split(',') if len(sys.argv)>3 else ['1','2','3','1nohl']
b=sb.Bridge(290);sid=b.studio_id('Game')
def run(code,dm):
    r=str(b.tool('execute_luau',{'code':code,'datamodel_type':dm,'studio_id':sid,'timeout':280})[1]);return r.replace('\\n','\n')
def bake(): return b'\nblender.exe' in subprocess.run(['tasklist'],capture_output=True).stdout.lower()
R=lambda p:open('tools/studio/r61/'+p+'.luau',encoding='utf-8').read()
job=re.sub(r'"seconds": \d+','"seconds": '+sec,R(fl+'_read'))
HL="local pg=game.Players.LocalPlayer.PlayerGui local n=0 for _,h in (%s):GetDescendants() do if h:IsA('Highlight') and (h.Parent==workspace or h:GetAttribute('BWHlTest')) then h:SetAttribute('BWHlTest',true) h.Parent=%s n+=1 end end return n"
for c in cases:
    t=c[0];run("workspace:SetAttribute('BWForceTier',%s)"%t,'Client')
    nohl='nohl' in c
    if nohl: print('highlights moved',run("local n=0 for _,h in workspace:GetChildren() do if h:IsA('Highlight') then h:SetAttribute('BWHlTest',true) h.Parent=game.Players.LocalPlayer.PlayerGui n+=1 end end return n",'Client'))
    time.sleep(3);b0=bake()
    run(R('measure_client'),'Client');run(job,'Server');run(R('measure_server'),'Server')
    q=run("local r=settings().Rendering return tostring(r.QualityLevel)..' saved '..tostring(UserSettings():GetService('UserGameSettings').SavedQualityLevel)",'Client')
    time.sleep(3);res=run(R('results'),'Client')
    print('== %s tier %s%s | graphics %s | %s'%(fl,t,' no highlight' if nohl else '',q,'BAKE' if b0 or bake() else 'no bake'));print(res,flush=True)
    if nohl: run("for _,h in game.Players.LocalPlayer.PlayerGui:GetChildren() do if h:IsA('Highlight') and h:GetAttribute('BWHlTest') then h.Parent=workspace end end",'Client')
run("workspace:SetAttribute('BWForceTier',nil)",'Client');b.close()
