import sys,os,json,glob
sys.path.insert(0,'tools/studio')
import studio_bridge as B
from PIL import Image
src,out=sys.argv[1:3]; os.makedirs(out,exist_ok=True)
b=B.Bridge(timeout=90); sid=b.studio_id('Game'); shots=json.load(open(src)); ims=[]
for s in shots:
    c,a=s['cam'],s['at']
    print(b.tool('execute_luau',{'studio_id':sid,'datamodel_type':'Client','code':f"workspace.R55Cam.Value=CFrame.lookAt(Vector3.new({c[0]},{c[1]},{c[2]}),Vector3.new({a[0]},{a[1]},{a[2]})) task.wait(.6) return workspace.CurrentCamera.CFrame.Position"})[1])
    im=[]
    for _ in range(2):
        try: ok,t,im=b.tool('screen_capture',{'studio_id':sid,'capture_id':s['id'],'datamodel_type':'Client'},30)
        except TimeoutError: print('timeout',s['id']); b.close(); b=B.Bridge(timeout=90); continue
        if im: break
    p=os.path.join(out,s['id']+'.jpg'); 
    if im: open(p,'wb').write(im[0][1]); ims.append(p)
b.close()
W=Image.new('RGB',(1660,402*((len(ims)+2)//3)))
for i,p in enumerate(ims): W.paste(Image.open(p).resize((553,402)),((i%3)*553,(i//3)*402))
W.save(os.path.join(out,'sheet.png'))
