# ====================================================================== procedural surfaces (Cycles, baked)
class NB:
    """Tiny node builder. Every surface returns (colour, roughness, metal, height_mm) sockets or values."""
    def __init__(self, name):
        self.mat = bpy.data.materials.new(name); self.nt = self.mat.node_tree; self.N = self.nt.nodes; self.Lk = self.nt.links
        for n in list(self.N): self.N.remove(n)
        self._co = None
    def set(self, node, key, val):
        s = None
        for sk in node.inputs:
            if sk.identifier == key or (sk.name == key and sk.enabled): s = sk; break
        if s is None: s = node.inputs[key] if isinstance(key, int) else node.inputs[key]
        if hasattr(val, 'is_output'): self.Lk.new(val, s)
        else:
            if isinstance(val, (tuple, list)) and len(val) == 3 and s.type == 'RGBA': val = (*val, 1)
            s.default_value = val
    def n(self, t, out=0, **kw):
        nd = self.N.new(t)
        for k, v in kw.items():
            if k.startswith('_'): setattr(nd, k[1:], v)
            else: self.set(nd, k.replace('__', ' '), v)
        return nd.outputs[out] if out is not None else nd
    def co(self):
        if self._co is None: self._co = self.n('ShaderNodeTexCoord', 'Object')
        return self._co
    def math(self, op, a, b=0.0, c=0.0, clamp=False):
        nd = self.N.new('ShaderNodeMath'); nd.operation = op; nd.use_clamp = clamp
        for i, v in enumerate((a, b, c)):
            if hasattr(v, 'is_output'): self.Lk.new(v, nd.inputs[i])
            else: nd.inputs[i].default_value = v
        return nd.outputs[0]
    def add(self, a, b): return self.math('ADD', a, b)
    def mul(self, a, b): return self.math('MULTIPLY', a, b)
    def sub(self, a, b): return self.math('SUBTRACT', a, b)
    def vmul(self, v, s):
        nd = self.N.new('ShaderNodeVectorMath'); nd.operation = 'MULTIPLY'
        self.Lk.new(v, nd.inputs[0]); nd.inputs[1].default_value = s; return nd.outputs[0]
    def smooth(self, x, a, b, lo=0.0, hi=1.0):
        return self.n('ShaderNodeMapRange', 'Result', _interpolation_type='SMOOTHSTEP', Value=x, **{'From Min': a, 'From Max': b, 'To Min': lo, 'To Max': hi})
    def mixc(self, f, a, b):
        nd = self.N.new('ShaderNodeMix'); nd.data_type = 'RGBA'; nd.clamp_factor = True
        for k, v in (('Factor_Float', f), ('A_Color', a), ('B_Color', b)): self.set(nd, k, v)
        return nd.outputs['Result_Color'] if 'Result_Color' in nd.outputs else nd.outputs[2]
    def mixf(self, f, a, b):
        nd = self.N.new('ShaderNodeMix'); nd.data_type = 'FLOAT'; nd.clamp_factor = True
        for k, v in (('Factor_Float', f), ('A_Float', a), ('B_Float', b)): self.set(nd, k, v)
        return nd.outputs[0]
    def noise(self, scale, detail=4.0, rough=.55, vec=None, stretch=None, dist=0.0, seed=0.0):
        v = vec or self.co()
        if stretch: v = self.vmul(v, stretch)
        if seed:
            nd = self.N.new('ShaderNodeVectorMath'); nd.operation = 'ADD'; self.Lk.new(v, nd.inputs[0]); nd.inputs[1].default_value = (seed, seed * 1.7, seed * .3); v = nd.outputs[0]
        return self.n('ShaderNodeTexNoise', 'Fac', Vector=v, Scale=scale, Detail=detail, Roughness=rough, Distortion=dist)
    def vor(self, scale, feature='F1', out='Distance', vec=None, rnd=1.0):
        v = vec or self.co()
        return self.n('ShaderNodeTexVoronoi', out, _feature=feature, Vector=v, Scale=scale, Randomness=rnd)
    def ao(self, dist=.05):
        return self.n('ShaderNodeAmbientOcclusion', 'AO', _samples=12, _only_local=True, Distance=dist)
    def edge(self, radius=.006, lo=.01, hi=.18):
        bv = self.n('ShaderNodeBevel', 'Normal', _samples=8, Radius=radius)
        g = self.n('ShaderNodeNewGeometry', 'Normal')
        nd = self.N.new('ShaderNodeVectorMath'); nd.operation = 'DOT_PRODUCT'
        self.Lk.new(bv, nd.inputs[0]); self.Lk.new(g, nd.inputs[1])
        return self.smooth(self.sub(1.0, nd.outputs['Value']), lo, hi)
    def xyz(self, v=None):
        nd = self.N.new('ShaderNodeSeparateXYZ'); self.Lk.new(v or self.co(), nd.inputs[0]); return nd.outputs
    def nrm(self):
        return self.xyz(self.n('ShaderNodeNewGeometry', 'Normal'))
    def img(self, im, uv='Design', ext='EXTEND', alpha=False):
        u = self.n('ShaderNodeUVMap', 'UV', _uv_map=uv)
        nd = self.n('ShaderNodeTexImage', None, _image=im, _extension=ext, _interpolation='Cubic', Vector=u)
        return nd.outputs['Alpha'] if alpha else nd.outputs['Color']
    def duv(self):
        return self.xyz(self.n('ShaderNodeUVMap', 'UV', _uv_map='Design'))
    def rgb(self, c): return self.n('ShaderNodeRGB', 'Color', **{}) if False else self._rgb(c)
    def _rgb(self, c):
        nd = self.N.new('ShaderNodeRGB'); nd.outputs[0].default_value = (*c, 1); return nd.outputs[0]
    def scalec(self, c, f):
        """colour * scalar socket (via MixRGB multiply)."""
        nd = self.N.new('ShaderNodeMix'); nd.data_type = 'RGBA'; nd.blend_type = 'MULTIPLY'
        self.set(nd, 'Factor_Float', 1.0); self.set(nd, 'A_Color', c)
        cc = self.n('ShaderNodeCombineXYZ', 0, X=f, Y=f, Z=f)
        self.Lk.new(cc, nd.inputs['B_Color']); return nd.outputs[2]

def paint(nb, base, under=(.42, .2, .12), rough=.5, chips=.5, grime=.7, rust=.25, hammer=0.0, fine=.25,
          hand=None, bare=(.33, .32, .3), streak=.0, dirt_z=None, chip_scale=10.0, gloss_wear=0.0):
    """Painted steel / iron / block. Chips on edges (Bevel node) down to primer then bare metal, AO grime,
    rust where chipped, optional hammer finish, worn band at hand height (object z range in metres)."""
    n1 = nb.noise(4, 6, .6); n2 = nb.noise(35, 5, .6, seed=3.1); n3 = nb.noise(chip_scale, 10, .72, seed=7.7, dist=.3)
    col = nb.mixc(n1, [c * .86 for c in base], [min(1, c * 1.1) for c in base])
    col = nb.mixc(nb.smooth(n2, .3, .8, 0, fine), col, [c * .7 for c in base])
    e = nb.edge()
    wear = nb.add(nb.mul(e, chips * 1.25), nb.mul(nb.sub(n3, .5), 1.1))
    if hand:
        z = nb.xyz()[2]
        band = nb.mul(nb.smooth(z, hand[0] - .1, hand[0] + .05), nb.smooth(z, hand[1] + .1, hand[1] - .05))
        wear = nb.add(wear, nb.mul(band, nb.mul(nb.noise(6, 6, .6, seed=2.2), hand[2] if len(hand) > 2 else .7)))
    spk = nb.smooth(nb.noise(60, 2, .5, seed=9.3), .74, .8, 0, chips * .6)
    wear = nb.add(wear, spk)
    chip = nb.smooth(wear, .62, .68); core = nb.smooth(wear, .78, .86)
    col = nb.mixc(chip, col, under); col = nb.mixc(core, col, bare)
    r = nb.n('ShaderNodeMath', 0)
    rr = nb.add(rough, nb.mul(nb.sub(n2, .5), .18))
    rr = nb.mixf(chip, rr, .7); rr = nb.mixf(core, rr, .45)
    if gloss_wear:
        rr = nb.mixf(nb.mul(e, gloss_wear), rr, .25)
    met = nb.mul(core, .8)
    if rust:
        rn = nb.noise(9, 8, .7, stretch=(1, 1, .18), seed=4.4)
        rm = nb.mul(nb.smooth(rn, .58, .74), rust)
        rm = nb.add(rm, nb.mul(core, nb.smooth(nb.noise(25, 4, .6, seed=5.5), .4, .6)))
        rm = nb.math('MINIMUM', rm, 1.0)
        rc = nb.mixc(nb.noise(30, 4, .6, seed=1.9), (.30, .14, .06), (.46, .24, .1))
        col = nb.mixc(rm, col, rc); rr = nb.mixf(rm, rr, .88); met = nb.mixf(rm, met, .1)
    if streak:
        sn = nb.noise(5, 6, .6, stretch=(1, 1, .05), seed=6.6)
        col = nb.mixc(nb.smooth(sn, .55, .8, 0, streak), col, [c * .6 for c in base])
    ao = nb.ao(.06)
    g = nb.mul(nb.sub(1.0, ao), grime)
    if dirt_z is not None:
        z = nb.xyz()[2]; g = nb.add(g, nb.mul(nb.smooth(z, dirt_z + .25, dirt_z), .45))
    g = nb.math('MINIMUM', g, 1.0)
    col = nb.mixc(nb.mul(g, .85), col, (.07, .06, .045)); rr = nb.mixf(g, rr, .85)
    h = nb.mul(chip, -.12)
    h = nb.add(h, nb.mul(core, -.06))
    if hammer:
        hv = nb.vor(260, 'F1', 'Distance'); h = nb.add(h, nb.mul(hv, -.05 * hammer))
        col = nb.mixc(nb.mul(hv, .35 * hammer), col, [c * .78 for c in base])
    h = nb.add(h, nb.mul(n2, .02))
    return col, rr, met, h

def metal(nb, base, rough=.3, tarnish=.5, rust=.0, grime=.6, brushed=0.0, pit=0.0):
    n1 = nb.noise(6, 6, .6); n2 = nb.noise(80 if not brushed else 4, 4, .6, stretch=(1, 1, 30) if brushed else None, seed=2.5)
    col = nb.mixc(n1, [c * .92 for c in base], base)
    t = nb.smooth(nb.noise(5, 8, .7, seed=3.3), .45, .8, 0, tarnish)
    col = nb.mixc(t, col, [c * .55 for c in base]); rr = nb.add(rough, nb.add(nb.mul(t, .3), nb.mul(nb.sub(n2, .5), .12)))
    met = nb.mixf(t, 1.0, .75)
    h = nb.mul(n2, .015)
    if pit:
        pv = nb.smooth(nb.noise(70, 3, .6, seed=8.8), .7, .78, 0, pit)
        col = nb.mixc(pv, col, (.25, .13, .06)); rr = nb.mixf(pv, rr, .9); met = nb.mixf(pv, met, 0.0); h = nb.add(h, nb.mul(pv, -.05))
    if rust:
        rm = nb.mul(nb.smooth(nb.noise(8, 8, .7, stretch=(1, 1, .2), seed=4.1), .55, .72), rust)
        col = nb.mixc(rm, col, (.36, .17, .07)); rr = nb.mixf(rm, rr, .9); met = nb.mixf(rm, met, 0.05)
    ao = nb.ao(.04); g = nb.mul(nb.sub(1.0, ao), grime)
    col = nb.mixc(g, col, (.08, .07, .05)); rr = nb.mixf(g, rr, .8); met = nb.mixf(g, met, .2)
    return col, rr, met, h

def bronze(nb, polish_y=None):
    """Cast bronze: green-black patina with verdigris packed in recesses, polished on the raised faces."""
    ao = nb.ao(.012); rec = nb.smooth(ao, .95, .6)
    n1 = nb.noise(18, 8, .65, seed=1.2); n2 = nb.noise(120, 3, .6, seed=2.2)
    pat = nb.mixc(n1, (.07, .055, .035), (.13, .10, .06))
    ver = nb.mixc(nb.noise(50, 6, .7, seed=6.1), (.16, .27, .22), (.30, .42, .35))
    vm = nb.math('MINIMUM', nb.add(nb.mul(rec, 1.3), nb.smooth(nb.noise(9, 6, .7, seed=4.4), .66, .8, 0, .4)), 1.0)
    col = nb.mixc(vm, pat, ver)
    rr = nb.mixf(vm, .55, .9); met = nb.mixf(vm, .55, 0.0)
    if polish_y is not None:
        y = nb.xyz()[1]; fy = nb.nrm()[1]
        pol = nb.mul(nb.smooth(y, polish_y + .0006, polish_y - .0004), nb.smooth(fy, -.6, -.95))
        pol = nb.mul(pol, nb.smooth(n1, .2, .45, .55, 1.0))
        bright = nb.mixc(n2, (.50, .34, .16), (.62, .45, .22))
        col = nb.mixc(pol, col, bright); rr = nb.mixf(pol, rr, .38); met = nb.mixf(pol, met, 1.0)
    h = nb.add(nb.mul(n2, .03), nb.mul(vm, .04))
    return col, rr, met, h

def imagesurf(nb, im, rough=.8, grime=.3, gloss=None, h_amt=.01, tint=None):
    col = nb.img(im)
    if tint: col = nb.mixc(.5, col, tint)
    n = nb.noise(40, 4, .6, seed=3.7)
    ao = nb.ao(.03); col = nb.mixc(nb.mul(nb.sub(1.0, ao), grime), col, (.06, .05, .04))
    col = nb.mixc(nb.smooth(nb.noise(3, 4, .5, seed=1.1), .5, .9, 0, .12), col, (.4, .35, .25))
    return col, nb.add(rough if gloss is None else gloss, nb.mul(nb.sub(n, .5), .08)), 0.0, nb.mul(n, h_amt)

def woodblack(nb):
    """Black-painted moulding over oak: grain shows through the paint, edges rubbed brown."""
    w = nb.n('ShaderNodeTexWave', 'Fac', Vector=nb.co(), Scale=60, Distortion=8, Detail=4, _wave_type='BANDS', _bands_direction='Z')
    e = nb.edge(.003, .02, .2)
    n = nb.noise(12, 6, .6)
    col = nb.mixc(n, (.03, .028, .025), (.06, .05, .045))
    rub = nb.smooth(nb.add(nb.mul(e, .9), nb.mul(n, .5)), .75, .95)
    col = nb.mixc(rub, col, (.25, .15, .08))
    return col, nb.mixf(rub, .45, .7), 0.0, nb.add(nb.mul(w, .04), nb.mul(rub, -.03))

def cork(nb):
    v = nb.vor(900, 'F1', 'Color'); f = nb.vor(900, 'F1', 'Distance')
    n = nb.noise(30, 6, .6)
    col = nb.mixc(nb.n('ShaderNodeSeparateColor', 0, Color=v), (.42, .28, .15), (.62, .44, .26))
    col = nb.mixc(nb.smooth(n, .55, .8, 0, .5), col, (.2, .13, .07))
    return col, .9, 0.0, nb.add(nb.mul(f, .2), nb.mul(n, .1))

def canvas(nb, base=(.72, .62, .45)):
    a = nb.n('ShaderNodeTexWave', 'Fac', Vector=nb.co(), Scale=400, _wave_type='BANDS', _bands_direction='X')
    b = nb.n('ShaderNodeTexWave', 'Fac', Vector=nb.co(), Scale=400, _wave_type='BANDS', _bands_direction='Y')
    c = nb.n('ShaderNodeTexWave', 'Fac', Vector=nb.co(), Scale=400, _wave_type='BANDS', _bands_direction='Z')
    weave = nb.mul(nb.add(nb.add(a, b), c), .33)
    n = nb.noise(10, 6, .6); ao = nb.ao(.03)
    col = nb.mixc(n, [x * .8 for x in base], base)
    col = nb.mixc(nb.smooth(nb.noise(4, 6, .7, seed=5.5), .5, .8, 0, .6), col, (.35, .28, .18))
    col = nb.mixc(nb.mul(nb.sub(1.0, ao), .9), col, (.08, .06, .04))
    return col, .9, 0.0, nb.mul(weave, .1)

def vinyl(nb, base=(.18, .26, .2)):
    cr = nb.sub(nb.vor(45, 'DISTANCE_TO_EDGE', 'Distance'), 0.0)
    crack = nb.smooth(cr, .04, .0)
    e = nb.edge(.01, .02, .25); n = nb.noise(8, 6, .6)
    worn = nb.smooth(nb.add(nb.mul(e, .8), nb.mul(n, .6)), .8, .95)
    col = nb.mixc(n, [c * .8 for c in base], base)
    col = nb.mixc(nb.mul(crack, nb.smooth(nb.noise(5, 4, .6, seed=3.3), .4, .7)), col, (.05, .05, .04))
    col = nb.mixc(worn, col, (.62, .55, .38))
    rr = nb.mixf(worn, nb.add(.35, nb.mul(n, .15)), .9)
    return col, rr, 0.0, nb.add(nb.mul(crack, -.08), nb.mul(worn, -.06))

def rubber(nb, base=(.05, .05, .05)):
    n = nb.noise(20, 5, .6); ao = nb.ao(.03)
    col = nb.mixc(n, base, [c * 1.6 + .02 for c in base]); col = nb.mixc(nb.smooth(nb.noise(6, 6, .6, seed=2), .55, .8, 0, .5), col, (.22, .2, .17))
    return col, nb.add(.75, nb.mul(n, .15)), 0.0, nb.mul(n, .03)

def ceiling_tile(nb, stain=None):
    """Mineral-fibre tile: fissures and pinholes, yellowed, optional rust water ring through Design UV."""
    w = nb.noise(25, 8, .7, dist=2.0)
    fis = nb.smooth(w, .64, .68); pin = nb.smooth(nb.vor(300, 'F1', 'Distance'), .12, .04)
    holes = nb.math('MAXIMUM', fis, pin)
    n = nb.noise(5, 6, .6, seed=1.5)
    col = nb.mixc(n, (.66, .64, .57), (.78, .76, .69))
    col = nb.mixc(nb.mul(holes, .8), col, (.35, .33, .29))
    rr = .92
    if stain is not None:
        st = nb.n('ShaderNodeSeparateColor', 0, Color=nb.img(stain))
        col = nb.mixc(st, col, (.42, .26, .12)); rr = nb.mixf(st, .92, .8)
    ao = nb.ao(.05); col = nb.mixc(nb.mul(nb.sub(1.0, ao), .8), col, (.12, .11, .09))
    return col, rr, 0.0, nb.add(nb.mul(holes, -.25), nb.mul(n, .05))

def diffuser(nb):
    """Yellowed prismatic acrylic with dead insects collected on the bottom."""
    x, y, z = nb.xyz()
    px = nb.math('PINGPONG', nb.mul(x, 1.0), .004); py = nb.math('PINGPONG', nb.mul(y, 1.0), .004)
    pr = nb.mul(nb.add(px, py), 60.0)
    n = nb.noise(6, 6, .6)
    col = nb.mixc(n, (.78, .72, .46), (.86, .8, .58))
    col = nb.mixc(nb.smooth(nb.noise(3, 4, .6, seed=2), .4, .8, 0, .5), col, (.62, .5, .26))
    bug = nb.mul(nb.smooth(nb.vor(80, 'F1', 'Distance', rnd=1.0), .1, .04), nb.smooth(nb.noise(4, 3, .5, seed=7), .5, .62))
    bug = nb.mul(bug, nb.smooth(z, -.06, -.11))
    col = nb.mixc(bug, col, (.05, .04, .03))
    ao = nb.ao(.03); col = nb.mixc(nb.mul(nb.sub(1.0, ao), .6), col, (.2, .17, .1))
    return col, nb.mixf(bug, .3, .8), 0.0, nb.add(pr, nb.mul(bug, .1))

def enamel(nb, base=(.9, .89, .84), chips=.5):
    """Vitreous enamel on steel: glossy, chips go straight to black steel with a rust ring."""
    n = nb.noise(5, 6, .6); e = nb.edge(.004, .02, .2)
    w = nb.add(nb.mul(e, chips * 1.3), nb.mul(nb.sub(nb.noise(16, 10, .75, seed=3.2, dist=.4), .5), 1.2))
    chip = nb.smooth(w, .62, .66); ring = nb.sub(nb.smooth(w, .5, .62), chip)
    col = nb.mixc(n, [c * .93 for c in base], base)
    col = nb.mixc(nb.math('MAXIMUM', ring, 0.0), col, (.45, .25, .12)); col = nb.mixc(chip, col, (.06, .06, .06))
    ao = nb.ao(.04); col = nb.mixc(nb.mul(nb.sub(1.0, ao), .7), col, (.1, .09, .07))
    return col, nb.mixf(chip, nb.add(.18, nb.mul(n, .1)), .75), 0.0, nb.mul(chip, -.15)

def tube(nb, half_len, black_end=True):
    x = nb.xyz()[0]; n = nb.noise(20, 4, .6)
    col = nb.mixc(n, (.88, .88, .85), (.95, .95, .92))
    if black_end:
        bk = nb.mul(nb.smooth(x, half_len - .09, half_len - .02), nb.smooth(nb.noise(30, 3, .5), .2, .5, .6, 1.0))
        col = nb.mixc(bk, col, (.08, .07, .06))
        bk2 = nb.smooth(x, -half_len + .06, -half_len + .02, 0, .5); col = nb.mixc(bk2, col, (.4, .38, .35))
    return col, .25, 0.0, 0.0

def crust(nb):
    n = nb.noise(60, 8, .75, dist=1.0); n2 = nb.noise(12, 6, .6, seed=2)
    col = nb.mixc(n2, (.78, .76, .68), (.9, .88, .82))
    col = nb.mixc(nb.smooth(n, .4, .7, 0, .5), col, (.55, .45, .32))
    return col, .95, 0.0, nb.mul(n, .5)

def rundecal(nb, sub_fn, sub_kw, rust=(.38, .17, .07), strength=1.0):
    """A rust run (or other stain) over a surface: substrate from the same procedural, streak from Design UV
    (u across, v = 1 at the source at the top fading downward)."""
    col, rr, met, h = sub_fn(nb, **sub_kw)
    u, v, _ = nb.duv()
    nw = nb.noise(18, 4, .6, vec=nb.n('ShaderNodeUVMap', 'UV', _uv_map='Design'), seed=1.0)
    cu = nb.math('ABSOLUTE', nb.sub(nb.add(u, nb.mul(nb.sub(nw, .5), .25)), .5))
    width = nb.add(.12, nb.mul(v, .3))
    m = nb.mul(nb.smooth(cu, width, nb.mul(width, .2)), nb.mul(nb.smooth(v, 0.0, .9), nb.smooth(v, 1.0, .93)))
    m = nb.mul(m, nb.add(.55, nb.mul(nb.noise(40, 6, .7, vec=nb.n('ShaderNodeUVMap', 'UV', _uv_map='Design'), stretch=(1, .1, 1), seed=2.0), .7)))
    m = nb.math('MINIMUM', nb.mul(m, strength), 1.0)
    col = nb.mixc(m, col, rust); rr = nb.mixf(m, rr, .85); met = nb.mixf(m, met, .0)
    return col, rr, met, h

def flat(nb, c, rough=.9, metal_=0.0):
    n = nb.noise(20, 4, .6); return nb.mixc(n, [x * .85 for x in c], c), rough, metal_, 0.0

def lens(nb, base=(.55, .04, .03)):
    n = nb.noise(25, 6, .6); cr = nb.smooth(nb.vor(60, 'DISTANCE_TO_EDGE', 'Distance'), .02, .0)
    col = nb.mixc(n, [c * .7 for c in base], base); col = nb.mixc(nb.mul(cr, .5), col, (.9, .6, .5))
    ao = nb.ao(.02); col = nb.mixc(nb.mul(nb.sub(1.0, ao), .6), col, (.05, .02, .02))
    return col, .18, 0.0, nb.mul(cr, -.03)

def grille(nb, im):
    holes = nb.n('ShaderNodeSeparateColor', 0, Color=nb.img(im))
    col, rr, met, h = metal(nb, (.8, .8, .8), .2, .6, 0, .7, pit=.4)
    col = nb.mixc(holes, col, (.02, .02, .02)); rr = nb.mixf(holes, rr, 1.0); met = nb.mixf(holes, met, 0.0)
    return col, rr, met, nb.add(h, nb.mul(holes, -.6))

def arrowband(nb, base, im):
    col, rr, met, h = paint(nb, base, chips=.4, rust=.2)
    a = nb.n('ShaderNodeSeparateColor', 0, Color=nb.img(im, ext='REPEAT'))
    wcol, _, _, _ = paint(nb, (.86, .85, .8), chips=.2, rust=0)
    return nb.mixc(a, col, wcol), rr, met, nb.add(h, nb.mul(a, .03))

