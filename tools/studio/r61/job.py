# Write a measuring job file. job.py scan|read out.luau '<json list>'
import json,sys
L=json.loads(sys.argv[3]);J={"mode":sys.argv[1]}
if sys.argv[1]=="scan":J["at"]=L
else:J["seconds"]=12;J["spots"]=[{"name":a,"p":b,"l":c} for a,b,c in L]
open(sys.argv[2],"w").write("workspace:SetAttribute('BWMeasureJob',[==["+json.dumps(J)+"]==]) return 'ok'")
