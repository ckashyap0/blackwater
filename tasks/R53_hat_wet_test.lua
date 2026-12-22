--!strict
-- texlua tasks/R53_hat_wet_test.lua <patched Hats.luau in scratch>
local f=assert(io.open(arg[1]))
local s=f:read('*a');f:close()
s=s:gsub('for ([%w_,]+) in (.-) do','for %1 in pairs(%2) do'):gsub('L%-=2.5','L=L-2.5')
-- Stub only footprint geometry. Force beats from outside drip range.
s=s:sub(1,assert(s:find('local function trail',1,true))-1)..'local function trail()end\n'..s:sub((assert(s:find('local beat=',1,true))))
local af=assert(io.open((arg[1]:gsub('\\','/'):gsub('F3Beats/Hats.luau','F3Anomalies.luau'))) )
local a=af:read('*a');af:close()
local guard=assert(a:match('function ctx.guard.-\n%s*end\n'))
local finish=assert(a:match('local function finish%(ctx%).-local function abort.-\n'))
finish=finish:gsub('in ctx._tracked do','in pairs(ctx._tracked) do')
local function test(sequence,missing,failed,swing)
 local warnings,failures,swaps=0,0,{}
 local clock,angle=0,0
 local cf={}
 local function frame(x)return setmetatable({angle=x,Inverse=function()return frame(-x)end},cf)end
 cf.__mul=function(x,y)return frame(x.angle+y.angle)end
 local cloned,destroyed,preloaded=0,0,0
 local template={IsA=function(_,k)return k=='SurfaceAppearance'end,GetAttribute=function()return 'local-map'end}
 function template:Clone()
  cloned=cloned+1
  swaps[cloned]={Destroy=function(self)assert(self.Parent);self.Parent=nil;destroyed=destroyed+1 end}
  return swaps[cloned]
 end
 local root={GetAttribute=function()end}
 function root:FindFirstChild(k)return self[k]end
 root['17_Anomalies']=root;root.B=root;root.HatRail=root
 function root:GetPivot()return {Position=0}end
 local color={Lerp=function()return 'dark'end}
 local function part(plain)
  local p={Color=color,Reflectance=0,Transparency=0,GetAttribute=function()end}
  p.IsA=function(_,k)return k=='BasePart' or (not plain and k=='MeshPart')end
  p.GetDescendants=function()return {}end
  p.dry={Parent=p,Color='original'}
  p.FindFirstChildOfClass=function()return p.dry end
  return p
 end
 for i=1,5 do
  root['Hook'..i]={FindFirstChild=function()return {CFrame=frame(0)}end,GetPivot=function()return frame(0)end,
   PivotTo=function(_,pose)if i==3 then angle=pose.angle end end}
  local mesh=part(false)
  root['Hat'..i]={mesh=mesh,IsA=function()return false end,GetDescendants=function()return {mesh}end}
  root['Wet'..i]=part(true);root['Wet'..i].Transparency=1
 end
 root.Hat1=part(true)
 local tick
 local svc={GetPlayers=function()return {{},{}} end,Heartbeat={Connect=function(_,fn)tick=fn;return {Disconnect=function()tick=nil end}end},
 FindFirstChild=function()if not missing then return template end end,PreloadAsync=function(_,list,cb)assert(list[1]=='local-map');preloaded=preloaded+1;cb(list[1],failed and 'Failure' or 'Success') end}
 local env=setmetatable({game={GetService=function()return svc end},workspace={CurrentCamera={WorldToViewportPoint=function()return {Z=34},true end}},warn=error,
  CFrame={Angles=function(_,_,x)return frame(x)end},os={clock=function()return clock end},
  Enum={AssetFetchStatus={Success='Success'}},beats={},log=function()end,
  table=setmetatable({find=function(t,x)for i,v in ipairs(t)do if v==x then return i end end end},{__index=table}),
  Color3={fromRGB=function(r,g,b)return r..','..g..','..b end},task={spawn=function(fn)fn()end},
  math=setmetatable({clamp=function(x,l,r)return math.max(l,math.min(x,r))end},{__index=math})},{__index=_G})
 local beat=assert(load(s,'Hats','t',env))()
 local ctx={floor=root,id='hats',_tracked={},_restore={},alive=function()return true end,
  sound=function()end,hook=function()end,root=function()
   if swing then return {Position=setmetatable({},{__sub=function()return {Magnitude=34}end})} end end,
  log=function(msg,asset,status)
   if msg:find('missing') then warnings=warnings+1 end
   if msg:find('preload') then assert(asset=='local-map' and status=='Failure');failures=failures+1 end
  end}
 env.ctx=ctx;env.beats.hats=beat
 local abort=assert(load(guard..'\n'..finish..'\nreturn abort','guard','t',env))()
 beat.Start(ctx)
 assert(preloaded==(missing and 0 or 1))
 assert(root.Hat4.mesh.Transparency==1)
 local gone=false
 for _,stage in ipairs(sequence)do
  beat.run(ctx,stage);tick()
  if stage=='open' then assert(root.Wet3.Transparency==.35)
  elseif stage=='middle' then gone=true;assert(root.Hat3.mesh.Transparency==1 and root.Wet3.Transparency==1)
  else assert(root.Hat1.Color=='dark' and root.Wet2.Transparency==.35)
   if gone then assert(root.Wet3.Transparency==1)end
  end
  assert(cloned==(missing and 0 or (stage=='payoff' and 2 or 1)))
 end
 assert(failures==(failed and 1 or 0))
 assert(warnings==((missing and #sequence>0) and 1 or 0))
 for _,wet in ipairs(swaps)do
  assert(wet.Color=='166,166,166' and wet.Parent.dry.Parent==nil)
 end
 if missing then
  local p=root.Hat3.mesh
  assert(p.dry.Parent==p and p.dry.Color=='166,166,166')
 end
 if swing then clock=.375;tick();assert(angle>.2)end
 abort(ctx);abort(ctx)
 assert(ctx._dead and ctx._finished and #ctx._restore==0 and angle==0)
 assert(not tick and cloned==destroyed and root.Hat1.Color==color and root.Hat1.Reflectance==0)
 for i=2,5 do local p=root['Hat'..i].mesh
  assert(p.dry.Parent==p and p.dry.Color=="original" and p.Transparency==0 and root['Wet'..i].Transparency==1)
 end
 print('PASS',table.concat(sequence,'+'),'cleanup',destroyed)
end
for _,seq in ipairs({{},{'open'},{'middle'},{'payoff'},{'open','payoff'},{'open','middle','payoff'}})do test(seq,false)end
test({'open','payoff'},true)



test({'open'},false,true)
test({'open','middle'},false,false,true)
print('PASS preload callback, fallback tint, detached dry surface and real guard abort mid-swing')
