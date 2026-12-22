from PIL import Image
import numpy as np,sys
from pathlib import Path
w=Path(sys.argv[1])
a,b=[np.asarray(Image.open(w/('CAM07_'+k+'.png')).convert('RGB')).astype(int) for k in ['Lit','Eyes']]
delta=np.max(abs(a-b),axis=2)
for thresh in (0,3,10,25):
 y,x=np.where(delta>thresh)
 print(thresh,len(x),min(x),max(x),min(y),max(y),np.sum(y>285))
import base64,hashlib
bw=Path(sys.argv[2])
refs=[bw/('BW3_Cam07_'+k+'.png') for k in ['Lit','Eyes','Empty']]
files=refs+[w/('CAM07_'+k+'.png') for k in ['Lit','Eyes']]
assert all(Image.open(p).size==(512,420) for p in files)
assert delta[280:].max()==0 and delta[:80].max()==0 and delta[:,:200].max()==0 and delta[:,350:].max()==0
images=['data:image/png;base64,'+base64.b64encode(p.read_bytes()).decode() for p in files]
(w/'sources.txt').write_text('\n'.join(hashlib.sha256(p.read_bytes()).hexdigest()+' '+p.name for p in files+[Path(sys.argv[3])]))
page="""<!doctype html><meta charset=utf-8><title>BlackWater / CAM 07</title>
<style>
body{margin:36px auto;max-width:1040px;background:#101613;color:#eeeae1;font:16px system-ui}h1{font-size:30px;margin:8px 0}small,h2,label,button{font:14px monospace;letter-spacing:.06em;color:#a3c8ac}section{display:grid;grid-template-columns:1fr 1fr;gap:16px}img{display:block;max-width:100%;height:auto}h2{margin-top:26px}button{padding:12px 18px;background:#1a2a21;border:1px solid #5a8262;cursor:pointer}button[aria-pressed=true]{background:#abd4ad;color:#09180e}input{vertical-align:middle}header{display:flex;align-items:center;justify-content:space-between;margin:22px 0}.mini img{width:var(--screen,192px)}p{color:#bcc3bc}</style>
<small>BLACKWATER &nbsp; / &nbsp; LEVEL 03 &nbsp; / &nbsp; LOCAL REVIEW</small>
<h1>CAM 07 &nbsp; Bypass booth</h1>
<p>Keep your eye on the collar and badge as Marty turns toward the camera. Both frames use the same booth light.</p>
<header><div><button onclick="pick(0)">Lit</button> <button onclick="pick(1)">Eyes</button> <button onclick="pick(2)">Empty</button></div>
<label>Preview width <input type=range min=96 max=512 step=8 value=192 oninput="resizeFeed(this.value)"> <span>192</span> px</label></header>
<section class=mini><div><small>LOCAL ORIGINAL</small><img alt="Original preview"></div><div><small>M6 CANDIDATE</small><img alt="M6 preview"></div></section>
<p>Preview width is adjustable. Live screen size and asset IDs await Studio. The empty frame is unchanged.</p>
<section id=full></section>
<script>
const src="""+__import__('json').dumps(images)+""";
const buttons=document.querySelectorAll('button'), preview=document.querySelectorAll('.mini img');
function pick(k){buttons.forEach((b,i)=>b.setAttribute('aria-pressed',i===k));preview[0].src=src[k];preview[1].src=src[k===2?2:k+3]}
function resizeFeed(x){document.documentElement.style.setProperty('--screen',x+'px');document.querySelector('span').textContent=x}
for(const [i,label] of [[0,'LIT / LOCAL ORIGINAL'],[3,'LIT / M6'],[1,'EYES / LOCAL ORIGINAL'],[4,'EYES / M6'],[2,'EMPTY / SHARED']]){
const div=document.createElement('div');div.innerHTML='<h2>'+label+'</h2><img alt="'+label+'">';div.lastChild.src=src[i];document.getElementById('full').append(div)}
pick(0)</script>"""
(w/'comparison.html').write_text(page,encoding='utf8')
print('PASS five embedded originals and renders, 512x420, motion bounded to head/neck')
