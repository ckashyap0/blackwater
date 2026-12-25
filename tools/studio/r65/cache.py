# Read only: sizes in Roblox's own asset cache on this PC, by asset type. Never prints addresses (they hold signed tokens).
import sqlite3,os,re,collections,sys
P=os.environ['LOCALAPPDATA'].replace('\\','/')+'/Roblox/rbx-storage.db'
def rows():
    c=sqlite3.connect('file:'+P+'?mode=ro',uri=True)
    size={i.hex():(s,a) for i,s,a in c.execute("select id,size,atime from files where category=10")}
    out=[]
    for i,ct,a in c.execute("select id,content,atime from files where category=11"):
        u=re.search(rb'/([0-9a-f]{32})\?',ct or b'');t=re.search(rb'assettypeid: (\d+)',ct or b'')
        if u: out.append((i.hex(),u[1].decode(),int(t[1]) if t else -1,a))
    return size,out
if __name__=='__main__':
    size,r=rows();hit=sum(1 for x in r if x[1] in size);print('address rows',len(r),'found in store',hit)
    T=collections.defaultdict(list);seen=set()
    for _,h,t,a in r:
        if h in size and h not in seen: seen.add(h);T[t].append(size[h][0])
    for k,v in sorted(T.items()):v.sort();print('type',k,'n',len(v),'MB %.0f avg %.0f KB median %.0f max %.0f'%(sum(v)/1e6,sum(v)/len(v)/1e3,v[len(v)//2]/1e3,v[-1]/1e3))
