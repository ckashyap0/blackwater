# R68 (Dec 27): the bypass key, its key switch pedestal and the dosing valve. Units: studs. Run inside Blender 5.
import bpy,math
sc=bpy.data.scenes.get('R68_Key') or bpy.data.scenes.new('R68_Key')
bpy.context.window.scene=sc
for o in list(sc.objects): bpy.data.objects.remove(o)
P=[]
COL={'Brass':((.55,.37,.13),.34,1),'Steel':((.42,.43,.44),.42,1),'Dark':((.055,.06,.065),.55,.7),'Paint':((.33,.37,.36),.58,.1),'Pipe':((.36,.38,.33),.6,.2),'Tag':((.62,.44,.05),.5,0),'TagBand':((.05,.05,.05),.6,0),'Black':((.004,.004,.004),.9,0),'Mark':((.75,.74,.68),.6,0)}
def mat(n): return bpy.data.materials.get('R68_'+n) or bpy.data.materials.new('R68_'+n)
def fin(o,m,bev=.012,seg=2,col=None):
    o.data.materials.clear(); o.data.materials.append(mat(m))
    if bev:
        b=o.modifiers.new('b','BEVEL'); b.width=bev; b.segments=seg; b.limit_method='ANGLE'; b.angle_limit=math.radians(35)
    for p in o.data.polygons: p.use_smooth=True
    w=o.modifiers.new('w','WEIGHTED_NORMAL'); w.keep_sharp=True
    o['grp']=col; P.append(o); return o
def box(g,m,c,s,bev=.012,rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=1,location=c,rotation=rot); o=bpy.context.object; o.scale=s
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); return fin(o,m,bev,col=g)
def cyl(g,m,c,r,h,axis='z',v=28,bev=.01,r2=None):
    rot={'z':(0,0,0),'x':(0,math.pi/2,0),'y':(math.pi/2,0,0)}[axis]
    if r2 is None: bpy.ops.mesh.primitive_cylinder_add(vertices=v,radius=r,depth=h,location=c,rotation=rot)
    else: bpy.ops.mesh.primitive_cone_add(vertices=v,radius1=r,radius2=r2,depth=h,location=c,rotation=rot)
    return fin(bpy.context.object,m,bev,col=g)
def tor(g,m,c,R,r,rot=(0,0,0),a=28,b=10):
    bpy.ops.mesh.primitive_torus_add(major_segments=a,minor_segments=b,major_radius=R,minor_radius=r,location=c,rotation=rot); return fin(bpy.context.object,m,0,col=g)
def cut(o,c,s,shape='box',r=0,axis='y'):
    if shape=='box':
        bpy.ops.mesh.primitive_cube_add(size=1,location=c); k=bpy.context.object; k.scale=s
    else:
        bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=r,depth=s,location=c,rotation={'y':(math.pi/2,0,0),'z':(0,0,0),'x':(0,math.pi/2,0)}[axis]); k=bpy.context.object
    bpy.context.view_layer.update()
    m=o.modifiers.new('c','BOOLEAN'); m.object=k; m.solver='EXACT'
    bpy.context.view_layer.objects.active=o
    while o.modifiers[0]!=m: bpy.ops.object.modifier_move_up(modifier=m.name)
    bpy.ops.object.modifier_apply(modifier=m.name); bpy.data.objects.remove(k)
# ---------- THE KEY. Barrel along Y (tip at y=-.62), bow at +Y, flat side up
g='Key'
cyl(g,'Brass',(0,-.18,0),.055,.86,'y',24,.006)
cyl(g,'Brass',(0,.06,0),.085,.05,'y',24,.008); cyl(g,'Brass',(0,.14,0),.095,.07,'y',24,.012); cyl(g,'Brass',(0,.215,0),.078,.035,'y',24,.008)
bit=box(g,'Brass',(-.115,-.46,0),(.17,.25,.055),.005)
cut(bit,(-.17,-.43,0),(.09,.035,.2)); cut(bit,(-.15,-.52,0),(.05,.04,.2)); cut(bit,(-.2,-.36,0),(.05,.04,.2))
cyl(g,'Brass',(0,-.615,0),.04,.03,'y',20,.01)
bow=cyl(g,'Brass',(0,.44,0),.235,.085,'z',40,.016)
for a in (90,210,330): cut(bow,(.105*math.cos(math.radians(a)),.44+.105*math.sin(math.radians(a)),0),.4,'cyl',.07,'z')
tor(g,'Steel',(0,.70,0),.135,.014,(math.radians(62),0,0),32,8)
tor(g,'Steel',(.004,.705,.012),.131,.013,(math.radians(62),0,0),32,8)
box(g,'Tag',(0,.67,.2),(.27,.36,.03),.01,(math.radians(127),0,0))
box(g,'TagBand',(0,.67,.2),(.275,.07,.034),.004,(math.radians(127),0,0))
# ---------- THE KEY SWITCH on its pedestal. You stand at -Y; keyhole centre (0,-.66,3.36)
g='Stand'
box(g,'Dark',(0,0,.05),(1.9,1.9,.1),.02)
for x in(-.76,.76):
    for y in(-.76,.76): cyl(g,'Steel',(x,y,.115),.1,.05,'z',6,.012); cyl(g,'Steel',(x,y,.17),.05,.09,'z',12,.008)
cyl(g,'Paint',(0,0,.16),.62,.14,'z',36,.03,.5); cyl(g,'Paint',(0,0,1.45),.44,2.5,'z',36,.01)
cyl(g,'Dark',(0,0,.62),.462,.05,'z',36,.01)
cyl(g,'Paint',(0,0,2.76),.56,.16,'z',36,.03)
box(g,'Paint',(0,0,3.32),(1.36,1.0,1.02),.07)
for x in(-.55,.55): box(g,'Paint',(x,0,3.32),(.09,1.08,.86),.03)
box(g,'Steel',(0,-.52,3.36),(.92,.06,.74),.02)
for x in(-.38,.38):
    for z in(3.07,3.65): cyl(g,'Dark',(x,-.565,z),.04,.03,'y',6,.006)
cyl(g,'Brass',(0,-.575,3.36),.215,.07,'y',36,.014)
esc=cyl(g,'Brass',(0,-.63,3.36),.15,.09,'y',32,.012)
cut(esc,(0,-.66,3.36),.2,'cyl',.066,'y'); cut(esc,(-.1,-.66,3.36),(.2,.2,.07))
cyl(g,'Black',(0,-.612,3.36),.14,.01,'y',24,0)
box(g,'Dark',(0,-.555,3.63),(.5,.02,.1),.006); box(g,'Brass',(0,-.566,3.63),(.46,.012,.07),.003)
box(g,'Mark',(-.215,-.553,3.36),(.06,.012,.022),.002); box(g,'Mark',(0,-.553,3.105),(.022,.012,.06),.002)
# the shaft the red wheel turns on comes out at the back
cyl(g,'Dark',(0,.56,2.4),.3,.3,'y',30,.02); cyl(g,'Paint',(0,.3,2.4),.4,.5,'y',30,.03); cyl(g,'Steel',(0,.78,2.4),.2,.16,'y',26,.015)
# ---------- THE DOSING VALVE on its own foot. Stem top z=2.19
g='Valve'
box(g,'Dark',(0,0,.04),(1.0,1.0,.08),.02)
for x in(-.38,.38):
    for y in(-.38,.38): cyl(g,'Steel',(x,y,.1),.055,.05,'z',6,.008)
cyl(g,'Paint',(0,0,.34),.12,.55,'z',20,.01)
cyl(g,'Dark',(0,0,.86),.27,.5,'x',28,.02); cyl(g,'Dark',(0,0,.86),.3,.3,'z',28,.05)
for x in(-.31,.31): cyl(g,'Dark',(x,0,.86),.36,.09,'x',28,.012)
for x in(-.4,.4): cyl(g,'Steel',(x,0,.86),.36,.07,'x',28,.012)
for x in(-.355,.355):
    for k in range(6):
        a=k*math.pi/3+.3; cyl(g,'Steel',(x,.29*math.cos(a),.86+.29*math.sin(a)),.034,.26,'x',6,.004)
cyl(g,'Dark',(0,0,1.16),.25,.09,'z',28,.012); cyl(g,'Steel',(0,0,1.24),.25,.06,'z',28,.012)
for k in range(6):
    a=k*math.pi/3; cyl(g,'Steel',(.2*math.cos(a),.2*math.sin(a),1.29),.03,.07,'z',6,.004)
cyl(g,'Dark',(0,0,1.42),.13,.32,'z',22,.015,.09); cyl(g,'Brass',(0,0,1.6),.1,.08,'z',6,.01); cyl(g,'Steel',(0,0,1.88),.05,.55,'z',16,.004)
cyl(g,'Brass',(0,0,2.17),.075,.05,'z',6,.01)
cyl(g,'Pipe',(.62,0,.86),.2,.4,'x',26,.006); cyl(g,'Pipe',(-.62,0,.86),.2,.4,'x',26,.006); cyl(g,'Steel',(-.84,0,.86),.34,.08,'x',28,.012)
# ---------- worn materials: edge wear from pointiness-free noise + cavity dirt (AO)
for n,(c,r,me) in COL.items():
    m=mat(n); m.use_nodes=True; t=m.node_tree; t.nodes.clear()
    out=t.nodes.new('ShaderNodeOutputMaterial'); b=t.nodes.new('ShaderNodeBsdfPrincipled'); t.links.new(b.outputs[0],out.inputs[0])
    co=t.nodes.new('ShaderNodeTexCoord')
    def noise(s,d=6,rg=.6):
        x=t.nodes.new('ShaderNodeTexNoise'); x.inputs['Scale'].default_value=s; x.inputs['Detail'].default_value=d; x.inputs['Roughness'].default_value=rg; t.links.new(co.outputs['Object'],x.inputs['Vector']); return x.outputs[0]
    def ramp(v,a,z):
        x=t.nodes.new('ShaderNodeMapRange'); x.inputs[1].default_value=a; x.inputs[2].default_value=z; t.links.new(v,x.inputs[0]); return x.outputs[0]
    def mixc(f,A,B):
        x=t.nodes.new('ShaderNodeMix'); x.data_type='RGBA'
        t.links.new(f,x.inputs[0])
        for i,q in((6,A),(7,B)):
            if isinstance(q,tuple): x.inputs[i].default_value=(*q,1)
            else: t.links.new(q,x.inputs[i])
        return x.outputs[2]
    ao=t.nodes.new('ShaderNodeAmbientOcclusion'); ao.inputs['Distance'].default_value=.12; ao.samples=16
    dirt=ramp(ao.outputs['AO'],.85,.35)
    base=mixc(ramp(noise(7),.35,.68),tuple(v*.8 for v in c),tuple(min(1,v*1.14) for v in c))
    if n in('Brass','Steel'): base=mixc(ramp(noise(19,8,.7),.56,.72),base,(.16,.10,.05) if n=='Brass' else (.16,.12,.09))
    if n in('Paint','Pipe','Dark','Tag'):
        rust=(.17,.075,.03)
        base=mixc(ramp(noise(11,9,.72),.62,.67),base,rust)
        base=mixc(ramp(noise(46,4,.6),.66,.7),base,(.09,.09,.09))
    base=mixc(dirt,base,(.022,.018,.014))
    t.links.new(base,b.inputs['Base Color']); b.inputs['Metallic'].default_value=me
    rr=t.nodes.new('ShaderNodeMapRange'); t.links.new(noise(15,6),rr.inputs[0]); rr.inputs[1].default_value=.3; rr.inputs[2].default_value=.7; rr.inputs[3].default_value=max(.08,r-.1); rr.inputs[4].default_value=min(1,r+.2)
    t.links.new(rr.outputs[0],b.inputs['Roughness'])
    bm=t.nodes.new('ShaderNodeBump'); bm.inputs['Strength'].default_value=.12 if n!='Black' else 0; bm.inputs['Distance'].default_value=.01; t.links.new(noise(60,5),bm.inputs['Height']); t.links.new(bm.outputs[0],b.inputs['Normal'])
# ---------- one mesh per thing
J={}
GL={g:[o for o in P if o['grp']==g] for g in('Key','Stand','Valve')}
for g in('Key','Stand','Valve'):
    bpy.ops.object.select_all(action='DESELECT'); L=GL[g]
    for o in L: o.select_set(True)
    bpy.context.view_layer.objects.active=L[0]; bpy.ops.object.convert(target='MESH'); bpy.ops.object.join()
    o=bpy.context.object; o.name='BW5_R68_'+g; bpy.ops.object.transform_apply(location=True,rotation=True,scale=True); J[g]=o
for o in J.values():
    for q in o.material_slots:
        if q.material is None: q.material=mat('Brass')
result={k:(len(o.data.polygons),[round(v,3) for v in o.dimensions]) for k,o in J.items()}
