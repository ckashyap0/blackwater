--!strict
-- One uniform scale for HUD panels authored at a fixed design size.
-- Panels are laid out in offsets with fixed TextSize (no TextScaled), then a single
-- UIScale grows or shrinks everything together, so text, padding and spacing keep
-- identical proportions on PC, phone, tablet and console.
local UIS=game:GetService('UserInputService')
local GuiService=game:GetService('GuiService')
local Hud={}
export type Options={referenceSize:Vector2?,fit:Vector2?,fitMargin:number?,min:number?,max:number?,consoleBoost:number?}
function Hud.IsTenFoot():boolean
 local ok,tenFoot=pcall(function()return GuiService:IsTenFootInterface()end)
 return (ok and tenFoot==true)or UIS.PreferredInput==Enum.PreferredInput.Gamepad
end
-- (Dec 13 uiscale, Ryan: 'on mobile and other devices make sure UI is scaled the SAME') ONE rule on every device:
-- every panel keeps its proportions to the screen. Its look is fixed at the 1280x720 design canvas (the size the
-- panels were built and checked at, = what its options gave there), and it grows/shrinks with
-- min(width/1280, height/720). No touch, tablet or console boosts any more. The only floor is the shared
-- readability floor FLOOR (a screen-size rule, not a device rule): it bites on screens smaller than ~960x540
-- (phones) so text stays readable and buttons tappable. The Lobby's ResponsiveScale uses the same numbers.
local DESIGN=Vector2.new(1280,720)
local FLOOR=.75
Hud.DESIGN,Hud.FLOOR=DESIGN,FLOOR
function Hud.Global(viewport:Vector2):number
 if viewport.X<=0 or viewport.Y<=0 then return 1 end
 return math.max(math.min(viewport.X/DESIGN.X,viewport.Y/DESIGN.Y),FLOOR)
end
function Hud.Factor(viewport:Vector2,options:Options?,tenFoot:boolean?):number
 local o:any=options or {}
 local lo,hi=o.min or .6,o.max or 1.15
 if o.fit then
  -- Whole panel must fit on screen with a margin (used for full-screen readers): proportional by definition.
  local m=o.fitMargin or .9
  return math.max(math.min(viewport.X*m/o.fit.X,viewport.Y*m/o.fit.Y),.3)
 end
 local ref=o.referenceSize or Vector2.new(960,600)
 local look=math.clamp(math.min(DESIGN.X/ref.X,DESIGN.Y/ref.Y),lo,hi) -- the panel as authored at 1280x720
 return look*Hud.Global(viewport)
end
-- (Dec 13 uiscale) A UIScale also multiplies its own panel's Scale size and leaves the panel's offset margins alone,
-- so on a bigger or smaller screen a '72% wide' box or a '40 px from the bottom' button drifted out of proportion.
-- Keep(panel, k, viewport, state): keeps the panel's authored Scale size (divided by k) and grows its offset margins
-- with the screen (times Global). Skipped while another script has moved / resized the panel itself.
function Hud.Keep(p:GuiObject,k:number,viewport:Vector2,st:any)
 local g=Hud.Global(viewport)
 if not st.size then st.size,st.pos=p.Size,p.Position end
 local a=st.size
 if (a.X.Scale~=0 or a.Y.Scale~=0) and k>0 and (st.setSize==nil or (p.Size.X.Scale==st.setSize.X.Scale and p.Size.Y.Scale==st.setSize.Y.Scale)) then
  local ns=UDim2.new(a.X.Scale/k,p.Size.X.Offset,a.Y.Scale/k,p.Size.Y.Offset);p.Size=ns;st.setSize=ns
 end
 local ap=st.pos
 if (ap.X.Offset~=0 or ap.Y.Offset~=0) and ((st.setPos==nil and p.Position==ap) or p.Position==st.setPos) then
  local np=UDim2.new(ap.X.Scale,math.floor(ap.X.Offset*g+.5),ap.Y.Scale,math.floor(ap.Y.Offset*g+.5));p.Position=np;st.setPos=np
 end
end
-- Adds a UIScale under target and keeps it current as the screen or input device changes.
function Hud.Attach(target:GuiObject,options:Options?):(UIScale,()->())
 local scale=Instance.new('UIScale');scale.Name='HudScale';scale.Parent=target
 local connections={}
 local keep={}
 local function refresh()
  local screen=target:FindFirstAncestorWhichIsA('LayerCollector')
  local size=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or (screen and (screen::any).AbsoluteSize) -- (Dec 13 uiscale) the whole screen, the same basis for every panel
  if size and size.X>0 and size.Y>0 then scale.Scale=Hud.Factor(size,options,Hud.IsTenFoot());Hud.Keep(target,scale.Scale,size,keep) end
 end
 table.insert(connections,UIS:GetPropertyChangedSignal('PreferredInput'):Connect(refresh))
 table.insert(connections,target.AncestryChanged:Connect(function()
  refresh()
  local screen=target:FindFirstAncestorWhichIsA('LayerCollector')
  if screen and not connections.screen then connections.screen=screen:GetPropertyChangedSignal('AbsoluteSize'):Connect(refresh)end
 end))
 local screen=target:FindFirstAncestorWhichIsA('LayerCollector')
 if screen then connections.screen=screen:GetPropertyChangedSignal('AbsoluteSize'):Connect(refresh)end
 refresh()
 return scale,function()for _,c in connections do c:Disconnect()end;table.clear(connections)end
end
return table.freeze(Hud)
