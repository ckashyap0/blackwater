"""audit_head.md + objects.md table + audit_tail.md -> tasks/R60_floor3_audit.md"""
import os
H=os.path.dirname(os.path.abspath(__file__));R=lambda n:open(H+'/'+n,encoding='utf-8').read()
o=R('objects.md').split('\n',1)[1].replace('| props/','| R60_floor3/props/')
open(H+'/../R60_floor3_audit.md','w',encoding='utf-8').write(R('audit_head.md').rstrip()+'\n\n## Every model\n'+o.rstrip()+'\n'+R('audit_tail.md'))
