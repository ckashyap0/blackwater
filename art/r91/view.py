import bpy,sys
from mathutils import Vector,Matrix
bpy.ops.wm.open_mainfile(filepath='/home/claude/teeth/BW_MartyMouth.blend');exec(open('scene.py').read())
arm=bpy.data.objects['MartyScreamRig']
for q in bpy.data.objects:
    if q.type=='MESH':q.hide_render=q.name not in('Face','Eyes','Hair','Teeth','Throat')
pose(arm,{'roar':1});shot('/tmp/v0.png',(.05,-.62,1.90),(0,-.13,1.855),125,samples=32);shot('/tmp/v1.png',(-.22,-.42,1.86),(0,-.13,1.85),110,samples=32)
