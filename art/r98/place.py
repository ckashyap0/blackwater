F=20.05; P=[]
def a(n,x,y,z,r=0): P.append((n,x,y,z,r))
a('PanelL1',-51,F,-12.15,90);a('PanelL2',-51,F,51.15,90);a('PanelRear',-10.15,F,63,180);a('PanelRearR',45.15,F,63,180);a('PanelRight',51,F,18,-90)
a('CorniceSide',-51,40,18,90);a('CorniceSide',51,40,18,-90);a('CorniceRear',-10.15,40,63,180);a('CorniceRearM',35,40,63,180);a('CorniceRearR',45.15,40,63,180);a('CorniceFront',0,40,-27,0)
for z in (-17.1,-7.2,49.2,59.1): a('Pilaster',-51,F,z,90);a('Sconce',-50.32,31.2,z,90)
a('Pilaster',51,F,-20,-90);a('Sconce',50.32,31.2,-20,-90)
for x in (-33,-11,11,33):
    a('Portal',x,F,-27,0);a('CabinSide',x-7.75,20.3,-32,90);a('CabinSide',x+7.75,20.3,-32,-90);a('Gate',x,20.45,-34.5,0)
for x in (-22,0,22): a('LiftPier',x,F,-27,0)
for x in (-46.96,46.96): a('EndPanel',x,F,-27,0)
for z in (-12,12,36,60): a('BeamX',0,40,z,0)
for x in (-16,16):
    a('BeamZ',x,40,18,90)
    for z in (-12,12,36,60): a('BeamBoss',x,40,z,0)
for x,z in ((-24.14,50),(27.86,50),(-30,3),(29,5),(0,20)): a('Chandelier',x,40,z,0)
for x in (-20,20): a('Sofa',x,F,22,180)
for x in (-27,27): a('PhoneTable',x,F,22,0)
for i,(x,z) in enumerate(((25,35),(-47,42),(-47,-21),(47,-21))): a('Urn',x,F,z,[0,140,60,215][i])
a('Desk',-43,F,-12.15,90);a('KeyRack',-51,26.9,-12.15,90)
for z in (0,20,40): a('BoardFrame',50,29.4,z,-90);a('PictureLight',48.99,37.75,z,-90)
for z in (-10,10,30,50): a('Window',51,32.2,z,-90)
a('Clock',-35,33,63,180);a('PortraitFrame',-19,32.5,63,180);a('WaterCooler',-49.6,F,-1.75,90);a('Medallion',0,20.07,0,0)
C={'Dark':('26262a','SmoothPlastic'),'Gray':('5a5a60','SmoothPlastic'),'Ivory':('e4e1da','SmoothPlastic'),'Steel':('8f8e8b','Metal'),'Marble':('242426','Marble'),'Leather':('1d1d20','Leather'),'Lacquer':('0c0c0e','SmoothPlastic'),
 'Glow':('fff0dc','Neon'),'Shade':('e9e2d2','Glass'),'Bone':('c4bfb4','SmoothPlastic'),'Paper':('e2dccd','SmoothPlastic'),'Bottle':('a9b6ba','Glass'),'Black':('111112','Marble'),'Gray2':('77767a','Marble')}
