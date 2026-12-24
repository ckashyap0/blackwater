# Rewrites only F3HallLook in Studio (Edit) from git's file. argv: the length the live text must have now.
import sys,glob;sys.path.insert(0,'tools/studio');import studio_bridge as sb
hl=open(glob.glob('places/game/src/**/F3HallLook.luau',recursive=True)[0],encoding='utf-8',newline='').read()
b=sb.Bridge(120)
print(str(b.tool('execute_luau',{'code':"local m=game.ReplicatedStorage.Game.Shared.Utilities.F3HallLook assert(#m.Source==%s,'live is '..#m.Source) m.Source=([===[\n%s]===]) return #m.Source"%(sys.argv[1],hl),'datamodel_type':'Edit','studio_id':b.studio_id('Game'),'timeout':60})[1])[:500],'want',len(hl.encode()));b.close()
