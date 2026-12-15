"""Join the framework and one kit into a single script Blender runs headless.

  python art/hq/assemble.py art/hq/kits/<kit>.py <out_script.py>
  "C:\\Program Files\\Blender Foundation\\Blender 5.2\\blender.exe" -b --factory-startup --python <out_script.py> -- <outdir>

Order matters: head, geom, surf, shape, bake, then the kit (the kit defines main()).
"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
PARTS = ['head.py', 'geom.py', 'surf.py', 'shape.py', 'bake.py']

def main():
    kit, out = sys.argv[1], sys.argv[2]
    with open(out, 'w', encoding='utf-8', newline='\n') as w:
        for p in PARTS:
            with open(os.path.join(HERE, 'framework', p), encoding='utf-8') as r:
                w.write(r.read())
        with open(kit, encoding='utf-8') as r:
            w.write(r.read())
    print('wrote', out)

if __name__ == '__main__':
    main()
