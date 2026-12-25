"""Preview of the front bumper corner, grey: blender -b --factory-startup --python CARDIR/asm.py --python tools/studio/r65/bumper_look.py -- OUT --shape --norender --only Car_Chrome,Car_Trim,Car_Lights,Car_Amber,Car_Tail,Car_Plate   (writes OUT.png)"""
import bpy, math, sys, re
from mathutils import Vector
out=sys.argv[sys.argv.index('--')+1]+'.png'
K=.3
for o in bpy.context.scene.objects:
    if o.type=='MESH': o.hide_render=not o.name.startswith('Car_Chrome')
for o in list(bpy.context.scene.objects):
    if o.type in('LIGHT','CAMERA'): bpy.data.objects.remove(o)
xs=[(o.matrix_world@v.co) for o in bpy.context.scene.objects if o.name.startswith('Car_Chrome') for v in o.data.vertices]
ymin=min(v.y for v in xs); front=ymin
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); bpy.context.scene.collection.objects.link(cam); cam.location=Vector((-4.0*K,front-1.9*K,3.4*K)); d=Vector((-2.9*K,front+.4*K,1.5*K))-cam.location; cam.rotation_euler=d.to_track_quat('-Z','Y').to_euler(); cam.data.angle=math.radians(62)
l=bpy.data.objects.new('l',bpy.data.lights.new('l','AREA')); bpy.context.scene.collection.objects.link(l); l.location=cam.location+Vector((-.6,-.2,.7)); l.rotation_euler=(Vector((-2.9*K,front,1.4*K))-l.location).to_track_quat('-Z','Y').to_euler(); l.data.energy=22; l.data.size=.5
s=bpy.context.scene; s.camera=cam; s.render.engine='BLENDER_EEVEE'; s.render.resolution_x,s.render.resolution_y=700,480; s.render.resolution_percentage=100; s.render.filepath=out; bpy.ops.render.render(write_still=True)
