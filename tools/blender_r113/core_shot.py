# Floor 4, the cut at 100 percent: one take, out of the player's eyes, once round the core, back into the eyes.
# This file holds the path itself and checks it against the room (boxes read from Studio, Edit, 2 January 2027, place version as it stood then).
# usage: python core_shot.py
import math
C=(0.0,-165.0); DUR=8.1; CATCH=2.35; EYE=-125.05
BOX=[(-10.5,-8.9,-125.4,-114,-183.5,-183.1,'CableChase'),(11.9,13.8,-115.7,-114.5,-178.8,-176.9,'LampHood'),(6.9,7.5,-118.4,-115.6,-150.8,-149.2,'EmergencyLamp'),
(18.1,28.5,-130.1,-114,-168.4,-163.6,'Pump R'),(-28.5,-18.1,-130.1,-114,-168.4,-163.6,'Pump L'),(-29.5,-22.6,-130,-114,-181.3,-174.7,'PressureFilter L'),(22.6,29.5,-130,-114,-179.3,-172.7,'PressureFilter R'),
(-30,-10,-122,-114,-171.2,-169.9,'Hoist'),(-17.2,-14.8,-130,-121.6,-183.5,-181.5,'Actuator'),(15.5,16.5,-130,-127.3,-183.5,-180.1,'FlowMeter'),(9,11.1,-130,-128.8,-178.9,-177.3,'Toolbox'),
(20,28.5,-130,-114,-156.9,-153.7,'FilterUnit R'),(-28.5,-20,-130,-114,-156.7,-153.5,'FilterUnit L'),(-17,-11,-130,-120.9,-155.2,-152.6,'Cubicle L'),(11,17,-130,-120.9,-155.2,-152.6,'Cubicle R'),
(12.1,15.9,-121.3,-114,-153.1,-152.4,'Conduits R'),(-15.9,-12.1,-121.3,-114,-153.1,-152.4,'Conduits L'),(-2.9,2.9,-130,-124.1,-160.4,-156.9,'Cooling'),(-7,7.3,-130,-118.5,-162.8,-156.9,'Platform'),
(-6.6,6.6,-130,-117.9,-183.5,-179.4,'Desk and screen'),(9.3,10.3,-119.2,-114.7,-176.4,-175.3,'HangingWires'),(-2.7,2.7,-114.9,-114,-176.5,-175.5,'Lamp M'),(17.3,22.7,-114.9,-114,-176.5,-175.5,'Lamp R'),(-22.7,-17.3,-114.9,-114,-176.5,-175.5,'Lamp L'),
(-5.4,5.4,-130,-120.4,-152.7,-151.3,'DoorFrame'),(-60,60,-140,-100,-190,-183.5,'Wall N'),(-60,60,-140,-100,-152.6,-140,'Wall S'),(-60,60,-114,-100,-190,-140,'Ceiling'),(-60,60,-140,-130,-190,-140,'Floor')]
CYL=[(7.0,-132.5,-115.3,'Drum'),(8.8,-119.5,-114.0,'Clamp ring')]
def cl(x): return max(0.,min(1.,x))
def sm(t,a,b): u=cl((t-a)/(b-a)); return u*u*u*(10-15*u+6*u*u)
def turn(t,t0=.35,t1=8.0,e=1.6):
    """0..1 once round: starts soft, even speed, ends soft"""
    T=t1-t0; x=max(0,min(T,t-t0)); v=1/(T-e)
    f=lambda x:v*(x*x/(2*e)-(1-math.cos(2*math.pi*x/e))*0) if x<=e else v*(x-e/2)
    return f(x) if x<=T-e else 1-f(T-x)
P=dict(back_r=10.5,front_r=12.8,side=2.5,back_y=-116.5,front_y=-125.0,inn=2.0)
def pos(t,start,sg,p=P):
    r0=math.hypot(start[0]-C[0],start[2]-C[1]); a0=math.atan2(start[2]-C[1],start[0]-C[0]); a=a0+sg*2*math.pi*turn(t)
    s=(1+math.sin(a))/2; R=p['front_r']+(p['back_r']-p['front_r'])*s+p['side']*math.cos(a)**2; Y=p['front_y']+(p['back_y']-p['front_y'])*sm(s,0,1)
    w=sm(t,.1,.1+p['inn'])*(1-sm(t,DUR-.05-p['inn'],DUR-.05)); r=r0+(R-r0)*w; y=start[1]+(Y-start[1])*w
    return (C[0]+r*math.cos(a),y,C[1]+r*math.sin(a))
def clear(q):
    b=(99,'')
    for x0,x1,y0,y1,z0,z1,n in BOX:
        d=math.sqrt(max(x0-q[0],0,q[0]-x1)**2+max(y0-q[1],0,q[1]-y1)**2+max(z0-q[2],0,q[2]-z1)**2); b=min(b,(d,n))
    rr=math.hypot(q[0]-C[0],q[2]-C[1])
    for r,y0,y1,n in CYL: b=min(b,(math.hypot(max(rr-r,0),max(y0-q[1],0,q[1]-y1)),n))
    return b
def worst(start,sg,p=P,n=162): return min((*clear(pos(DUR*i/n,start,sg,p)),round(DUR*i/n,2)) for i in range(n+1))
def aim(t,start,own,sg=1):
    """yaw (0 = towards the desk, + = to the right), pitch and view angle. own = (yaw, pitch) when the cut starts"""
    q=pos(t,start,sg); s=(1+math.sin(math.atan2(q[2]-C[1],q[0]-C[0])))/2; ly=-121.0+1.5*sm(s,0,1)
    cy=math.degrees(math.atan2(C[0]-q[0],-(C[1]-q[2]))); cp=math.degrees(math.atan2(ly-q[1],math.hypot(q[0]-C[0],q[2]-C[1])))
    k=.5-.5*math.cos(math.pi*cl((t-.10)/2.55)); mid=unwrap(CATCH,start,sg)
    d0=(aim0(start,sg)-own[0]+mid+180)%360-180-mid                       # the short way round to where the core is at CATCH
    yaw=own[0]+(d0+unwrap(t,start,sg))*k
    pit=own[1]+(cp-own[1])*k; pit=pit+(-2-pit)*sm(t,6.3,DUR)
    fov=70-6*sm(t,.3,2.3)+9*sm(t,CATCH,CATCH+.5)-3*sm(t,5.5,DUR)
    return yaw,pit,fov
def aim0(start,sg): return math.degrees(math.atan2(C[0]-start[0],-(C[1]-start[2])))
def unwrap(t,start,sg): return sg*360*turn(t)
if __name__=='__main__':
    bad=n=0; worst_=(9,)
    for z in [-178+.5*i for i in range(21)]:
        for x in range(-17,18):
            s=(x,EYE,z)
            if clear(s)[0]<.6: continue
            n+=1; w=worst(s,1,P,80); worst_=min(worst_,(*w,s))
            if w[0]<.5: bad+=1; print('blocked',x,z,'%.2f'%w[0],w[1])
    print(n,'places to stand, blocked',bad,'| least air',worst_)
    st=(0,EYE,-177.6); last=None; top=0
    for i in range(244):
        t=i/30; y,pp,f=aim(t,st,(0,-20)); top=max(top,abs(y-last)*30 if last is not None else 0); last=y
    print('fastest turn of the view %.0f deg/s'%top)
    for t in(0,.5,1,1.5,2,2.35,3,4,5,6,7,7.6,8.1):
        q=pos(t,st,1); y,pp,f=aim(t,st,(0,-20)); print('%.2f | %5.1f %6.1f %6.1f | yaw %4.0f pitch %3.0f | %2.0f | air %.1f'%(t,*q,y,pp,f,clear(q)[0]))
