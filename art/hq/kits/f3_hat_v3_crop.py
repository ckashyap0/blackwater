import bpy,sys,json,numpy as np,shutil
from pathlib import Path
src,d=map(lambda x:Path(x).resolve(),sys.argv[-2:])
assert src!=d
d.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
man=json.loads((src/'manifest.json').read_text())
kit=man['kit']
bpy.ops.import_scene.fbx(filepath=str(src/(kit+'.fbx')),use_image_search=False)
for obj in bpy.context.scene.objects:
    uv=obj.data.uv_layers[0].data
    print(obj.name,min(v.uv.y for v in uv),max(v.uv.y for v in uv))
    assert max(v.uv.y for v in uv)<=.5
    for v in uv:v.uv.y*=2
bpy.ops.export_scene.fbx(filepath=str(d/(kit+'.fbx')),object_types={'MESH'},axis_forward='-Z',axis_up='Y',mesh_smooth_type='OFF',use_tspace=True,use_mesh_modifiers=False,bake_anim=False,path_mode='RELATIVE')
def pixels(p):
    im=bpy.data.images.load(str(p),check_existing=False)
    im.colorspace_settings.name='Non-Color'
    ar=np.empty(im.size[0]*im.size[1]*4,np.float32)
    im.pixels.foreach_get(ar)
    return ar.reshape(im.size[1],im.size[0],4)
for fn in man['texture_sets'][kit]['maps'].values():
    ar=pixels(src/fn)[:512]
    im=bpy.data.images.new(fn,1024,512,alpha=False)
    im.colorspace_settings.name='Non-Color'
    im.pixels.foreach_set(ar.ravel())
    im.filepath_raw=str(d/fn);im.file_format='PNG';im.save()
    assert np.max(abs(pixels(d/fn)[:,:,:3]-ar[:,:,:3]))<.0001
    print(fn,'pixel match')
man['texture_sets'][kit]['height_px']=512
(d/'manifest.json').write_text(json.dumps(man,indent=2))
(d/'_work').mkdir(exist_ok=True)
for f in (src/'_work').glob('*.npy'):shutil.copyfile(f,d/'_work'/f.name)
v=(Path(__file__).resolve().parents[1]/'verify.py').read_text(encoding='utf8').replace('(size, size)','(size, 512)').replace('size * size * 4','size * 512 * 4').replace('return resolution * np.sqrt','return np.sqrt(resolution*512) * np.sqrt')
(d/'verify_rect.py').write_text(v)

