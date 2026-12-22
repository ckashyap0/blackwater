"""Blender 5.2.3 background render. Open the unmodified BW_Marty_M6.blend.
Arguments after -- are the original BW3 directory and a fresh destination.
"""
import bpy, sys, math
from pathlib import Path
from mathutils import Matrix, Vector
bw,dst=map(Path,sys.argv[-2:])
assert Path(bpy.data.filepath).name=='BW_Marty_M6.blend'
assert bw.resolve()!=dst.resolve()
dst.mkdir(parents=True,exist_ok=True)
s=bpy.context.scene
obj=bpy.data.objects
s.render.engine='CYCLES'
s.cycles.samples=20
s.cycles.use_denoising=False
s.cycles.use_adaptive_sampling=False
s.cycles.use_animated_seed=False
s.cycles.seed=7
s.cycles.max_bounces=4
s.cycles.diffuse_bounces=0
s.cycles.glossy_bounces=0
s.render.use_border=False
s.render.dither_intensity=0
s.render.use_compositing=True
s.render.film_transparent=True
s.render.resolution_x=512
s.render.resolution_y=420
s.render.resolution_percentage=100
s.render.image_settings.file_format='PNG'
s.render.image_settings.color_mode='RGB'
s.render.image_settings.color_depth='8'
s.view_settings.view_transform='Standard'
s.view_settings.look='None'
s.view_settings.exposure=0
s.view_settings.gamma=1
s.world=bpy.data.worlds.new('Dark booth')
s.world.color=(.003,.006,.004)
for im in bpy.data.images:
 if im.name.startswith('BW_Marty_M6_'):
  im.filepath=str(bw/'marty_m6'/(im.name+'.png'))
  im.reload()
  assert im.size[0]==2048
obj['Clipboard'].hide_render=True
cam=s.camera=obj['PrevCam']
cam.location=(.018,-2.25,1.88)
cam.rotation_euler=(Vector((-.035,0,1.87))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.lens=79
cam.data.sensor_width=36
cam.data.sensor_fit='HORIZONTAL'
cam.data.shift_x=cam.data.shift_y=0
cam.data.dof.use_dof=False
for name,location,power,tone,width in [
 ('Key',(.6,-.49,2.78),14,(.49,1,.54),.33),
 ('Fill',(-.65,-1.1,1.85),1.25,(.44,.83,.49),.8),
 ('Rim',(-.38,.25,2.75),2,(.52,.85,.65),.44)]:
 lamp=obj[name]
 lamp.location=location
 lamp.rotation_euler=(Vector((0,0,1.82))-lamp.location).to_track_quat('-Z','Y').to_euler()
 lamp.data.type='AREA'
 lamp.data.energy=power
 lamp.data.color=tone
 lamp.data.size=width
# Wired safety glass aligned with the Empty plate in screen coordinates.
bpy.ops.mesh.primitive_plane_add(size=2)
glass=bpy.context.object
glass.name='CAM07 wired glass'
glass.parent=cam
glass.location=(0,0,-.45)
glass.rotation_euler=(0,0,0)
glass.visible_shadow=False
mat=bpy.data.materials.new('CCTV glass')
mat.use_nodes=True
glass.data.materials.append(mat)
nt=mat.node_tree
nt.nodes.clear()
def node(t):return nt.nodes.new(t)
def link(x,i):
 if isinstance(x,(float,int)):i.default_value=x
 else:nt.links.new(x,i)
def calc(op,a,b):
 n=node('ShaderNodeMath')
 n.operation=op
 link(a,n.inputs[0]);link(b,n.inputs[1])
 return n.outputs[0]
sep=node('ShaderNodeSeparateXYZ')
link(node('ShaderNodeTexCoord').outputs['Window'],sep.inputs[0])
x=calc('MULTIPLY',sep.outputs[0],512)
y=calc('MULTIPLY',sep.outputs[1],420)
def wires(coord,offset,pitch):
 u=calc('MODULO',calc('ADD',coord,pitch-offset),pitch)
 return calc('GREATER_THAN',calc('MINIMUM',u,calc('SUBTRACT',pitch,u)),1.9)
clear=calc('MULTIPLY',wires(x,7,80),wires(y,55,80))
scan=calc('ADD',.77,calc('MULTIPLY',.2,calc('SINE',calc('MULTIPLY',y,2*math.pi/3),0)))
value=calc('MULTIPLY',scan,calc('ADD',.025,calc('MULTIPLY',.975,clear)))
tr=node('ShaderNodeBsdfTransparent')
link(value,tr.inputs[0])
link(tr.outputs[0],node('ShaderNodeOutputMaterial').inputs[0])
# Keep the exact Empty plate outside the actor.
tree=bpy.data.node_groups.new('CAM07','CompositorNodeTree')
s.compositing_node_group=tree
tree.interface.new_socket(name='Image',in_out='OUTPUT',socket_type='NodeSocketColor')
out=tree.nodes.new('NodeGroupOutput')
bg=tree.nodes.new('CompositorNodeImage')
bg.image=bpy.data.images.load(str(bw/'BW3_Cam07_Empty.png'))
assert tuple(bg.image.size)==(512,420)
fg=tree.nodes.new('CompositorNodeRLayers')
over=tree.nodes.new('CompositorNodeAlphaOver')
tree.links.new(bg.outputs['Image'],over.inputs['Background'])
grade=tree.nodes.new('CompositorNodeHueSat')
grade.inputs['Saturation'].default_value=.65
tree.links.new(fg.outputs['Image'],grade.inputs[0])
tree.links.new(grade.outputs[0],over.inputs['Foreground'])
tree.links.new(over.outputs[0],out.inputs[0])
rig=obj['MartyRig']
head=rig.pose.bones['Head']
base=head.matrix.copy()
for phase,yaw,roll in [('Lit',-11,0),('Eyes',1,2)]:
 if phase=='Eyes':
  # Hold the Lit exposure on the shirt and background so sampling and shadows
  # cannot make the body flicker between stills.
  hold=tree.nodes.new('CompositorNodeImage')
  hold.image=bpy.data.images.load(str(dst/'CAM07_Lit.png'))
  mask=tree.nodes.new('CompositorNodeEllipseMask')
  mask.inputs['Position'].default_value=(273/512,1-176/420)
  mask.inputs['Size'].default_value=(154/512,195/512)
  blur=tree.nodes.new('CompositorNodeBlur')
  blur.inputs['Size'].default_value=(6,6)
  tree.links.new(mask.outputs[0],blur.inputs[0])
  combine=tree.nodes.new('CompositorNodeAlphaOver')
  tree.links.new(hold.outputs[0],combine.inputs['Background'])
  tree.links.new(over.outputs[0],combine.inputs['Foreground'])
  tree.links.new(blur.outputs[0],combine.inputs['Factor'])
  tree.links.new(combine.outputs[0],out.inputs[0])
 head.matrix=Matrix.Translation(base.translation)@Matrix.Rotation(math.radians(yaw),4,'Z')@Matrix.Rotation(math.radians(roll),4,'Y')@Matrix.Translation(-base.translation)@base
 bpy.context.view_layer.update()
 s.render.filepath=str(dst/('CAM07_'+phase+'.png'))
 bpy.ops.render.render(write_still=True)

