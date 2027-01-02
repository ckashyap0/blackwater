import bpy,sys
exec(open('mouth.py').read());bpy.ops.wm.open_mainfile(filepath=SRC);exec(open('scene.py').read())
arm=bpy.data.objects['MartyScreamRig'];o=build();o.parent=arm;m=o.modifiers.new('A','ARMATURE');m.object=arm
N=1024
def hexl(c):return tuple(c)+(1,)
class T:
    def __init__(s,name):
        s.m=bpy.data.materials.new(name);s.m.use_nodes=True;s.n=s.m.node_tree.nodes;s.l=s.m.node_tree.links;s.b=s.n['Principled BSDF']
        a=s.n.new('ShaderNodeAttribute');a.attribute_name='A';x=s.n.new('ShaderNodeSeparateXYZ');s.l.new(a.outputs['Vector'],x.inputs[0]);s.t,s.r,s.e=x.outputs
        g=s.n.new('ShaderNodeNewGeometry');s.pos=g.outputs['Position']
        tc=s.n.new('ShaderNodeTexCoord');s.obj=tc.outputs['Object'];s.uv=tc.outputs['UV']
    def noise(s,sc,det=5,ro=.6,co=None,dist=0,sx=(1,1,1)):
        mp=s.n.new('ShaderNodeMapping');s.l.new(co or s.obj,mp.inputs[0]);mp.inputs['Scale'].default_value=sx
        q=s.n.new('ShaderNodeTexNoise');q.inputs['Scale'].default_value=sc;q.inputs['Detail'].default_value=det;q.inputs['Roughness'].default_value=ro;q.inputs['Distortion'].default_value=dist;s.l.new(mp.outputs[0],q.inputs['Vector']);return q.outputs[0]
    def ramp(s,f,stops):
        q=s.n.new('ShaderNodeValToRGB');e=q.color_ramp.elements;s.l.new(f,q.inputs[0])
        while len(e)<len(stops):e.new(.5)
        for i,(p,c) in enumerate(stops):e[i].position=p;e[i].color=hexl(c if len(c)==3 else c)
        return q.outputs[0]
    def mix(s,f,a,b,mode='MIX'):
        q=s.n.new('ShaderNodeMixRGB');q.blend_type=mode
        for v,i in((f,0),(a,1),(b,2)):
            if isinstance(v,(int,float)):q.inputs[i].default_value=v if i==0 else (v,v,v,1)
            elif isinstance(v,tuple):q.inputs[i].default_value=hexl(v)
            else:s.l.new(v,q.inputs[i])
        return q.outputs[0]
    def math(s,op,a,b=0,c=0):
        q=s.n.new('ShaderNodeMath');q.operation=op
        for v,i in((a,0),(b,1),(c,2)):
            if isinstance(v,(int,float)):q.inputs[i].default_value=v
            else:s.l.new(v,q.inputs[i])
        return q.outputs[0]
    def bump(s,h,dist,st=1,prev=None):
        q=s.n.new('ShaderNodeBump');q.inputs['Distance'].default_value=dist;q.inputs['Strength'].default_value=st;s.l.new(h,q.inputs['Height'])
        if prev:s.l.new(prev,q.inputs['Normal'])
        return q.outputs[0]
G=lambda v:(v,v,v)
# ENAMEL: brown root and tartar at the gum, yellowed body with streaks running down it, grey glassy edge, hairline cracks
t=T('enamel');blot=t.noise(260,6,.65);t2=t.math('ADD',t.t,t.math('MULTIPLY',t.math('SUBTRACT',blot,.5),.16))
body=t.ramp(t2,[(0,(.085,.035,.012)),(.09,(.22,.105,.035)),(.20,(.50,.33,.145)),(.42,(.66,.53,.31)),(.78,(.70,.62,.44)),(.97,(.42,.40,.34))])
old=t.ramp(t2,[(0,(.06,.024,.010)),(.12,(.17,.075,.026)),(.30,(.37,.215,.085)),(.60,(.50,.37,.19)),(.97,(.33,.28,.20))])
c=t.mix(t.ramp(t.r,[(.35,G(0)),(1,G(.85))]),body,old)
streak=t.noise(420,4,.7,sx=(1,1,.10));c=t.mix(t.ramp(streak,[(.52,G(0)),(.74,G(.55))]),c,(.27,.135,.045),'MIX')
crack=t.math('ABSOLUTE',t.math('SUBTRACT',t.noise(240,3,.5,dist=1.2,sx=(1,1,.05)),.5));ck=t.math('MULTIPLY',t.ramp(crack,[(0,G(1)),(.007,G(0))]),t.ramp(t.noise(330,2,.5),[(.50,G(0)),(.62,G(1))]));c=t.mix(t.math('MULTIPLY',ck,.40),c,(.13,.065,.03))
spot=t.ramp(t.noise(900,2,.5),[(.70,G(0)),(.78,G(1))]);c=t.mix(t.math('MULTIPLY',spot,.45),c,(.16,.08,.03))
t.l.new(c,t.b.inputs['Base Color']);t.l.new(t.ramp(t.math('ADD',t.math('MULTIPLY',blot,.5),t.math('MULTIPLY',ck,.4)),[(.15,G(.16)),(.6,G(.46))]),t.b.inputs['Roughness'])
n=t.bump(t.noise(500,4,.6,sx=(1,1,.16)),.00022);n=t.bump(t.math('SUBTRACT',0,ck),.00016,1,n);n=t.bump(t.noise(1900,3,.6),.00005,1,n);t.l.new(n,t.b.inputs['Normal'])
# GUM: dark and swollen at the margin (t=1), paler where it is stretched over a root, small veins, wet
g=T('gum');nn=g.noise(190,6,.6);c=g.ramp(g.math('ADD',g.t,g.math('MULTIPLY',g.math('SUBTRACT',nn,.5),.5)),[(.0,(.175,.040,.038)),(.45,(.33,.105,.090)),(.72,(.40,.155,.125)),(.90,(.27,.050,.048)),(1,(.135,.018,.022))])
c=g.mix(g.ramp(g.r,[(0,G(.38)),(.6,G(0))]),c,(.50,.24,.19))
vein=g.math('ABSOLUTE',g.math('SUBTRACT',g.noise(330,4,.6,dist=2.2),.5));vk=g.ramp(vein,[(0,G(1)),(.020,G(0))]);c=g.mix(g.math('MULTIPLY',vk,.42),c,(.17,.022,.040))
c=g.mix(g.math('MULTIPLY',g.e,.55),c,(.20,.055,.048));g.l.new(c,g.b.inputs['Base Color']);g.l.new(g.ramp(nn,[(.3,G(.12)),(.75,G(.34))]),g.b.inputs['Roughness'])
n=g.bump(g.noise(650,3,.5),.00022);n=g.bump(g.noise(2100,2,.5),.00008,1,n);n=g.bump(vk,.00010,1,n);g.l.new(n,g.b.inputs['Normal'])
# TONGUE: rough with papillae, a dull coat down the middle, dark at the back
u=T('tongue');nn=u.noise(170,6,.65);c=u.ramp(u.t,[(0,(.36,.105,.095)),(.4,(.30,.080,.075)),(1,(.10,.018,.020))])
c=u.mix(u.math('MULTIPLY',u.math('MULTIPLY',u.r,nn),.95),c,(.40,.27,.20));vo=u.n.new('ShaderNodeTexVoronoi');vo.inputs['Scale'].default_value=950;u.l.new(u.obj,vo.inputs['Vector']);d=vo.outputs[0]
c=u.mix(.45,c,u.ramp(d,[(0,G(1)),(.75,G(.45))]),'MULTIPLY');u.l.new(c,u.b.inputs['Base Color']);u.l.new(u.ramp(nn,[(.3,G(.18)),(.7,G(.42))]),u.b.inputs['Roughness'])
n=u.bump(u.math('SUBTRACT',1,d),.00055);n=u.bump(nn,.0006,1,n);u.l.new(n,u.b.inputs['Normal'])
for q in(t,g,u):o.data.materials.append(q.m)
# islands
bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.average_islands_scale();bpy.ops.uv.pack_islands(rotate=True,margin=.004,margin_method='FRACTION');bpy.ops.object.mode_set(mode='OBJECT')
print('tris',sum(len(p.vertices)-2 for p in o.data.polygons),'verts',len(o.data.vertices))
S=bpy.context.scene;S.render.engine='CYCLES'
pose(arm,{'roar':1})
for q in bpy.data.objects:q.hide_render=q is not o
def bake(kind,name,cs,samples,**k):
    im=bpy.data.images.new(name,N,N,alpha=False);im.colorspace_settings.name=cs
    for q in(t,g,u):
        x=q.n.get('BT') or q.n.new('ShaderNodeTexImage');x.name='BT';x.image=im;q.n.active=x
    S.cycles.samples=samples;bpy.ops.object.bake(type=kind,margin=6,**k);im.filepath_raw=f'/home/claude/teeth/{name}.png';im.file_format='PNG';im.save();return im
bake('DIFFUSE','col','sRGB',4,pass_filter={'COLOR'});bake('ROUGHNESS','rgh','Non-Color',4);bake('NORMAL','nrm','Non-Color',8)
S.world=S.world or bpy.data.worlds.new('w');S.world.light_settings.distance=.02;bake('AO','ao','Non-Color',48)
from PIL import Image
c=np.asarray(Image.open('col.png').convert('RGB')).astype(float)/255;a=np.asarray(Image.open('ao.png').convert('L')).astype(float)/255
a=np.clip(a,0,1)[...,None]**.9;warm=np.array([1,.90,.86]);Image.fromarray((np.clip(c*(a+(1-a)*.10*warm),0,1)*255).astype('uint8')).save('BW_MartyMouth_Color.png')
Image.open('nrm.png').convert('RGB').save('BW_MartyMouth_Normal.png');Image.open('rgh.png').convert('L').save('BW_MartyMouth_Rough.png')
# what the game will draw: one material, three maps
f=bpy.data.materials.new('MartyMouth');f.use_nodes=True;nt=f.node_tree;b=nt.nodes['Principled BSDF']
def img(p,cs):
    x=nt.nodes.new('ShaderNodeTexImage');x.image=bpy.data.images.load('/home/claude/teeth/'+p);x.image.colorspace_settings.name=cs;return x.outputs[0]
nt.links.new(img('BW_MartyMouth_Color.png','sRGB'),b.inputs['Base Color']);nt.links.new(img('BW_MartyMouth_Rough.png','Non-Color'),b.inputs['Roughness']);nm=nt.nodes.new('ShaderNodeNormalMap');nt.links.new(img('BW_MartyMouth_Normal.png','Non-Color'),nm.inputs['Color']);nt.links.new(nm.outputs[0],b.inputs['Normal'])
o.data.materials.clear();o.data.materials.append(f)
for p in o.data.polygons:p.material_index=0
bpy.data.objects['Teeth'].name='OldTeeth';o.name='Teeth';o.data.name='Teeth'
bpy.ops.wm.save_as_mainfile(filepath='/home/claude/teeth/BW_MartyMouth.blend')
