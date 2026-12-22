--!strict
-- Edit-mode read only. No PreloadAsync or network requests.
local materials = game:GetService("MaterialService")
local cp = game:GetService("ContentProvider")
local light = game:GetService("Lighting")
local props = workspace:FindFirstChild("BlackwaterAuthoring")
assert(props and game.PlaceId == 96605018559143, "Expected BlackWater Game in Edit")
local level = assert(props:FindFirstChild("Level3"))
local root = assert(level:FindFirstChild("06_Props"))
local report: any = {
    place = game.PlaceId, version = game.PlaceVersion, groups = {}, pipes = {}, areas = {},
    status = {}, duplicates = {}, sharedNormal = {}, variants = {},
    lighting = {clock = light.ClockTime, brightness = light.Brightness,
        ambient = light.Ambient:ToHex(), outdoor = light.OutdoorAmbient:ToHex(),
        specular = light.EnvironmentSpecularScale, diffuse = light.EnvironmentDiffuseScale,
        exposure = light.ExposureCompensation, shadows = light.GlobalShadows},
}
local variants: {[string]: any} = {}
for _, v in materials:GetDescendants() do
    if v:IsA("MaterialVariant") then
        if variants[v.Name] then report.duplicates[v.Name] = true end
        variants[v.Name] = v
        if v.NormalMap == "rbxassetid://125483026191785" then
            table.insert(report.sharedNormal, v:GetFullName())
        end
    end
end
local function capture(name: string)
    local v = variants[name]
    if not v or report.duplicates[name] or report.variants[name] then return end
    local maps = {ColorMap=v.ColorMap, NormalMap=v.NormalMap, RoughnessMap=v.RoughnessMap, MetalnessMap=v.MetalnessMap}
    for _, id in maps do
        if id ~= "" and not report.status[id] then
            local ok, result = pcall(function() return cp:GetAssetFetchStatus(id).Name end)
            report.status[id] = if ok then result else "unavailable"
        end
    end
    report.variants[name] = {maps=maps, base=v.BaseMaterial.Name, tile=v.StudsPerTile}
end
for _, name in {"BW5_P_PaintGrey","BW3_PipeBlue","BW5_P_PaintRed"} do capture(name) end
local function round(n: number) return math.round(n*100000)/100000 end
local function vec(p: Vector3) return {round(p.X),round(p.Y),round(p.Z)} end
report.capturedUTC = DateTime.now():ToIsoDate()
report.skipped = {}
local groups: {[string]: any} = {}
for _, area in {"HallRack","BigPlant.PlantPipes","Entry.Services","HallFill2.LanePipes"} do
    local folder: Instance? = root
    for _, name in string.split(area, ".") do
        if folder then folder = folder:FindFirstChild(name) end
    end
    report.areas[area] = if folder then 0 else -1
    report.skipped[area] = {total=0, RailMitre90__Galv=0}
    if not folder then continue end
    for i, p in folder:GetDescendants() do
        if i%500 == 0 then task.wait() end
        if not p:IsA("BasePart") or p.Transparency >= 1 then continue end
        local s, cf = p.Size, p.CFrame
        local kind = "other"
        local radius = math.min(s.Y,s.Z)/2
        if p:IsA("MeshPart") and p.MeshId == "rbxassetid://136788258404183"
            and math.abs(s.X-2*s.Z)<.01 and math.abs(s.Y-2*s.Z)<.01 then
            kind = "bend"
            radius = s.Z/2
        elseif p.Name == "Flange" and math.abs(s.Y-s.Z)<.01 and s.X<s.Y then
            kind = "flange"
        elseif p:IsA("Part") and p.Shape == Enum.PartType.Cylinder and math.abs(s.Y-s.Z)<.01 then
            kind = if p.Name == "RoofCollar" then "collar" else "run"
        end
        local name, mat, color = p.MaterialVariant, p.Material.Name, p.Color:ToHex()
        local v = variants[name]
        local match = if name == "" then "no variant" elseif report.duplicates[name] then "duplicate"
            elseif not v then "missing" elseif mat == v.BaseMaterial.Name then "match" else "mismatch"
        local surface = p:FindFirstChildOfClass("SurfaceAppearance") ~= nil
        local key = table.concat({area,kind,name,mat,color,tostring(surface)}, "|")
        if not groups[key] then
            capture(name)
            groups[key]={area=area,kind=kind,variant=name,material=mat,color=color,surface=surface,result=match,count=0}
            table.insert(report.groups,groups[key])
        end
        groups[key].count += 1
        report.areas[area] += 1
        if kind ~= "other" then
            table.insert(report.pipes,{path=area.."."..string.sub(p:GetFullName(),#folder:GetFullName()+2).."#"..tostring(i),
                kind=kind,c=vec(cf.Position),x=vec(cf.RightVector),y=vec(cf.UpVector),r=round(radius),h=round(s.X/2)})
        else
            local bucket = report.skipped[area]
            bucket.total += 1
            if p:IsA("MeshPart") and p.MeshId=="rbxassetid://115899548844975" then
                bucket.RailMitre90__Galv += 1
            end
        end
    end
end
report.expected = {pipes=#report.pipes,groups=#report.groups,sharedNormal=#report.sharedNormal}
return game:GetService("HttpService"):JSONEncode(report)

