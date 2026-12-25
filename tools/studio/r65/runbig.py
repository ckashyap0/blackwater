import sys;sys.path.insert(0,'tools/studio');import studio_bridge as sb
b=sb.Bridge(290);sid=b.studio_id('Game')
r=b.tool('execute_luau',{'code':open(sys.argv[1],encoding='utf-8').read(),'datamodel_type':sys.argv[2],'studio_id':sid,'timeout':280})
print(str(r[1])[:900000]);b.close()
