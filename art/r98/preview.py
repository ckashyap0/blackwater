import sys; from build import *; from place import P,C
def srgb(h): return tuple(((int(h[i:i+2],16)/255)**2.2) for i in (0,2,4))+(1,)
def mat(n,h,r=.45,m=0,e=0,a=1):
    q=bpy.data.materials.new(n); q.use_nodes=True; b=q.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=srgb(h); b.inputs['Roughness'].default_value=r; b.inputs['Metallic'].default_value=m; b.inputs['Alpha'].default_value=a
    if e: b.inputs['Emission Color'].default_value=srgb(h); b.inputs['Emission Strength'].default_value=e
    return q
def V(x,y,z): return Vector((x,-z,y))
def look(o,p,t): o.location=V(*p); o.rotation_euler=(V(*t)-V(*p)).to_track_quat('-Z','Y').to_euler()
def light(p,col,e,r=.4): l=bpy.data.lights.new('l','POINT'); l.energy=e; l.color=srgb(col)[:3]; l.shadow_soft_size=r; o=bpy.data.objects.new('l',l); o.location=V(*p); bpy.context.collection.objects.link(o)
def bx(n,cx,cy,cz,sx,sy,sz,m):
    me=bpy.data.meshes.new(n); b=bmesh.new(); bmesh.ops.create_cube(b,size=1); b.to_mesh(me); b.free(); o=bpy.data.objects.new(n,me); o.location=V(cx,cy,cz); o.scale=(sx,sz,sy); me.materials.append(m); bpy.context.collection.objects.link(o)
def setup(w=960,h=540,s=24):
    sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=s; sc.cycles.use_denoising=True; sc.render.resolution_x=w; sc.render.resolution_y=h; sc.view_settings.view_transform='AgX'; sc.render.image_settings.file_format='JPEG'; sc.cycles.max_bounces=4
    wd=bpy.data.worlds.new('w'); sc.world=wd; wd.use_nodes=True; wd.node_tree.nodes['Background'].inputs[0].default_value=(.05,.055,.06,1); wd.node_tree.nodes['Background'].inputs[1].default_value=1
    cam=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',cam); bpy.context.collection.objects.link(co); sc.camera=co; return sc,co
def shot(sc,co,p,t,f,fov=70): look(co,p,t); co.data.angle=radians(fov); sc.render.filepath=f; bpy.ops.render.render(write_still=True)
if __name__=='__main__':
    info,objs=build(); M={}
    for k,(h,m) in C.items(): M[k]=mat(k,h,{'Metal':.3,'Leather':.42,'Marble':.18,'Neon':.5,'Glass':.1}.get(m,.35),1 if m=='Metal' else 0,2.2 if m=='Neon' else 0,.5 if k=='Bottle' else 1)
    for n,o in objs.items(): o.data.materials.append(M[n.split('__')[1]])
    sc,co=setup()
    if sys.argv[1]=='room':
        for o in objs.values(): o.hide_render=True
        for n,x,y,z,r in P:
            for k,o in objs.items():
                if k.split('__')[0]==n: q=bpy.data.objects.new(k,o.data); q.location=V(x,y,z); q.rotation_euler=(0,0,radians(r)); bpy.context.collection.objects.link(q)
        wall=mat('wall','5a5957',.8); blk=mat('blk','0b0b0b',.7); fa=mat('fa','2c2c2d',.6); f1=mat('f1','4a4a49',.12); f2=mat('f2','161617',.12)
        bx('back',0,30,64,106,20,2,wall);bx('L1',-52,30,-18.5,2,20,43,wall);bx('L2',-52,30,51.5,2,20,25,wall);bx('Lh',-52,37.5,21,2,5,36,wall);bx('gal',-70,30,21,2,20,40,wall);bx('roof',0,40.5,12,106,1,106,blk);bx('cab',0,30,-37.5,106,20,1,blk);bx('cr',0,36.4,-32,106,1,9.5,blk)
        for z,l in ((-26.75,26.5),(0,13),(20,13),(40,13),(58.75,10.5)): bx('rw',52,32.2,z,2,10,l,wall)
        bx('rl',52,23.6,12,2,7.2,104,wall);bx('rh',52,38.6,12,2,2.8,104,wall)
        for x in (-46.8,-22,0,22,46.8): bx('fc',x,30,-27.5,8.4 if abs(x)>40 else 2.8,20,1,fa)
        for x in (-33,-11,11,33):
            bx('hd',x,37.7,-27.5,19.2,4.6,1,fa);bx('lt',x,33.8,-28,15.6,2.4,2,fa);bx('oc',x,33.7,-26.95,5,1.6,.2,M['Lacquer']);bx('pq',x,37.5,-26.9,9.4,2.4,.1,M['Lacquer']);bx('sl',x-8,28,-32,.5,16,9,fa);bx('sr',x+8,28,-32,.5,16,9,fa);bx('bf',x,20.2,-32,17,.2,10,blk)
            bx('tb',x,30.8,-32,6.4,.2,.6,mat('tube','b7cfd1',.5,0,6)); light((x,30,-31.5),'cfe0e2',260)
        for i in range(17):
            for j in range(15): bx('t',-48+6*i,20,-24+6*j,6,.1,6,f1 if (i+j)%2 else f2)
        for z in (0,20,40): bx('sc',49.76,29.4,z,.05,15.4,11.4,M['Lacquer']); light((47.5,37,z),'fff0dc',300)
        for n,x,y,z,r in P:
            if n=='Chandelier': light((x,y-5.4,z),'fff0dc',2600,1)
            if n=='Sconce': light((x+(1.2 if r==90 else -1.2),y+1.6,z),'ffecd2',420)
        for x in (-22,0,22): light((x,36,-17),'f4f2ee',900,.6)
        sc.view_settings.exposure=.8
        V_={'lift':((0,27,30),(0,28.5,-27)),'lift2':((-18,26,-8),(-34,29,-30)),'left':((-22,26.5,8),(-52,27,-14)),'right':((14,27,34),(51,29,6)),'rear':((6,28,2),(-16,29,63)),'sofa':((20,25.5,12.5),(22,22.5,22.5))}
        for k in sys.argv[2].split(','): shot(sc,co,*V_[k],f'/tmp/r98_{k}.jpg',74 if k!='sofa' else 55)
