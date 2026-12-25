"""Painted kits of batches 3 and 4: one storage folder, ServerStorage.BackupR60.B34_PaintKit, that stations.luau and wash.luau clone from.
  python tools/studio/r60b3/paint_kit.py text            writes the Luau to the temp folder only, no Studio (also checks every manifest)
  python tools/studio/r60b3/paint_kit.py build           Edit mode, Studio turn held: inserts the eight FBX packages, builds the folder, removes the packages
First upload every folder: python tools/studio/kit_upload.py <BW3/f3_paint_NAME> F3P_NAME"""
import json, pathlib, sys, tempfile
HERE = pathlib.Path(__file__).resolve(); sys.path.insert(0, str(HERE.parents[1]))
BW = pathlib.Path(r'C:\Users\chinm\Downloads\BlackWaterModels\BW3'); KITS = 'point lab stand table panel gauge handle bottles'.split()
# pieces the scripts colour themselves, or plain water and light: no texture. (colour, transparency)
PLAIN = {'ComparatorUnit_Milk': ((92, 90, 82), 0), 'SampleBottleRaw_Water': ((48, 44, 34), .1), 'SampleBottleClear_Water': ((166, 174, 162), .55), 'SampleBottleRaw_Black': ((8, 8, 8), 0)}
CLEAR = {'_Glass': .7, '_Tubes': .45}   # textured and see-through
SKIP = {'ComparatorUnit_Chart'}         # the paper is a part with the drawn line on it


def rows(need_ids):
    out = []
    for k in KITS:
        d = BW / ('f3_paint_' + k); man = json.loads((d / 'manifest.json').read_text()); up = json.loads((d / 'upmap.json').read_text()) if (d / 'upmap.json').exists() else {}
        assert up or not need_ids, k + ' is not uploaded'
        aid = lambda f: '' if up.get(f) == 'BLACK' else 'rbxassetid://%s' % up.get(f, '?')
        for m in man['meshes']:
            n = m['name']
            if n in SKIP: continue
            r = dict(kit=k, name=n, size=m['size_studs'], pivot=m['pivot_offset_roblox_studs'], tris=m['tris']); t = m['roblox']['Transparency'] if m.get('roblox') else 0
            if n in PLAIN: r['rgb'], r['clear'] = PLAIN[n]
            elif '_Lamp_' in n: r['rgb'], r['clear'] = (60, 58, 52), 0
            else:
                p = man['texture_sets'][m['texture_set']]['maps']; r.update(color=aid(p['Color']), normal=aid(p['Normal']), rough=aid(p['Rough']), metal=aid(p['Metal']), clear=t)
                assert not need_ids or all('?' not in r[q] for q in ('color', 'normal', 'rough', 'metal')), n
            out.append(r)
        if need_ids: out[-1]['fbx'] = str(up[man['kit'] + '.fbx'])
    assert len({r['name'] for r in out}) == len(out), 'a name twice'
    return out


def lua(v):
    if isinstance(v, (int, float)): return repr(v)
    if isinstance(v, str): return json.dumps(v)
    if isinstance(v, (list, tuple)): return '{' + ','.join(map(lua, v)) + '}'
    return '{' + ','.join('%s=%s' % (k, lua(x)) for k, x in v.items()) + '}'


BUILD = '''assert(not game:GetService('RunService'):IsRunning(),'edit only')
local root=assert(game:GetService('ServerStorage'):FindFirstChild('BackupR60'),'no BackupR60')
local kit=Instance.new('Folder') kit.Name='B34_PaintKit' kit:SetAttribute('Note','R60 painted kits of batches 3 and 4, clone from here')
for _,r in %s do
 local raw=assert(workspace:FindFirstChild('R60P_'..r.kit),'package missing '..r.kit) local src=assert(raw:FindFirstChild(r.name,true),'mesh missing '..r.name)
 local k=src.Size.X/r.size[1] assert(math.abs(src.Size.Y/r.size[2]/k-1)<.02 and math.abs(src.Size.Z/r.size[3]/k-1)<.02,r.name..' is not scaled evenly '..tostring(src.Size))
 local p=src:Clone() for _,c in p:GetChildren() do c:Destroy() end
 p.Size=Vector3.new(r.size[1],r.size[2],r.size[3]) p.PivotOffset=CFrame.new(r.pivot[1],r.pivot[2],r.pivot[3])
 p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false p.CollisionFidelity=Enum.CollisionFidelity.Box
 p.TextureID='' p.Material=Enum.Material.SmoothPlastic p.Color=r.rgb and Color3.fromRGB(r.rgb[1],r.rgb[2],r.rgb[3]) or Color3.new(1,1,1) p.Transparency=r.clear if r.clear>0 then p.CastShadow=false end
 if r.color then local s=Instance.new('SurfaceAppearance') s.ColorMap,s.NormalMap,s.RoughnessMap=r.color,r.normal,r.rough if r.metal~='' then s.MetalnessMap=r.metal end s.Parent=p end
 p:PivotTo(CFrame.identity) p.Parent=kit
end
local old=root:FindFirstChild('B34_PaintKit') if old then old:Destroy() end kit.Parent=root
for _,n in %s do workspace['R60P_'..n]:Destroy() end
return 'paint kit: '..#kit:GetChildren()..' pieces'
'''


def main(job):
    r = rows(job == 'build'); code = BUILD % (lua([{k: v for k, v in x.items() if k not in ('fbx', 'tris')} for x in r]), lua(KITS)); f = pathlib.Path(tempfile.gettempdir()) / 'f3_paint_kit.luau'; f.write_text(code)
    print(len(r), 'pieces,', len(code), 'characters,', f)
    if job != 'build': return
    import studio_bridge as sb
    b = sb.Bridge(200); g = b.studio_id('Game'); fbx = {x['kit']: x['fbx'] for x in r if 'fbx' in x}
    for k in KITS: print(k, b.tool('insert_asset', {'assetId': fbx[k], 'assetName': 'R60P_' + k, 'assetType': 'Model', 'datamodel_type': 'Edit', 'parentPath': 'game.Workspace', 'studio_id': g})[1])
    print(b.tool('execute_luau', {'code': code, 'datamodel_type': 'Edit', 'studio_id': g, 'timeout': 180})[1]); b.close()


if __name__ == '__main__': main(sys.argv[1])
