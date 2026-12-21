--!nonstrict
-- (Dec 14 f3windows) THE JOB WINDOW, shared by every floor that has on-screen jobs:
--   Floor 4  ControlRoomController + StarterGui.ControlRoomTasks (upload / wires / dials / radio)
--   Floor 3  F3WindowController   + StarterGui.F3Tasks         (dose / scope)
-- Lifted as it was out of ControlRoomController (its old copy: ServerStorage.BW_ScriptBackups.ControlRoomController_Dec13f3windows).
-- Each window is an authored ScreenGui with the same shell: Dim, Window (CanvasGroup: WindowScale UIScale, Close,
-- Body with one panel per job, Done). This module only opens it (freezes the view and frees the pointer, the same as
-- reading a paper; one uniform scale so the window fits any screen; gamepad starts on a control), closes it (a cancel
-- tells the server) and reports a success (the server checks the answer). The jobs themselves live in the controllers.
local TweenService=game:GetService('TweenService')
local UIS=game:GetService('UserInputService')
local GuiService=game:GetService('GuiService')
local Scope=require(script.Parent.CleanupScope)
local HudScale=require(script.Parent.HudScale)
local JobWindow={};JobWindow.__index=JobWindow
local EASE=TweenInfo.new(.22,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)
-- opts:
--   gui         the authored ScreenGui (AuthoredGui.Get copy)
--   player      the local player
--   input       InputController (SetBlocked)
--   blockKey    InputController block key ('L4Task')
--   serialAttr  player attribute holding the server's serial for the open job ('EHL4TaskSerial')
--   remote      function() -> RemoteEvent (Cancel / Done go to it)
--   controls    function() -> PlayerModule controls or nil
--   sound       function(key, volume, speed) ('beep' on open, 'good' on success)
--   onChange    function(w or nil): the controller keeps its own _window in step
function JobWindow.new(opts)
 return setmetatable({gui=opts.gui,player=opts.player,input=opts.input,blockKey=opts.blockKey,serialAttr=opts.serialAttr,
  remote=opts.remote,controls=opts.controls,sound=opts.sound,onChange=opts.onChange,window=nil},JobWindow)
end
function JobWindow:_Sound(key,volume,speed)if self.sound then pcall(self.sound,key,volume,speed) end end
function JobWindow:_Set(w)self.window=w;if self.onChange then self.onChange(w) end end
function JobWindow:_Remote()return self.remote and self.remote() end
-- o: build=function(w,body) (fills the job's panel), first=function(body)->GuiObject (gamepad start), opened=function(w)
function JobWindow:Open(id,o)
 o=o or {}
 if self.window then self:Close(false,true) end
 local g=self.gui;local win=g:FindFirstChild('Window');if not win then return end
 local serial=self.player:GetAttribute(self.serialAttr)
 local w={id=id,serial=serial,scope=Scope.new(),done=false,gui=g,win=win,body=win.Body}
 self:_Set(w)
 -- freeze the view and free the pointer while the window is up (same as reading a paper)
 self.player:SetAttribute('EHLoreOpen',true);self.input:SetBlocked(self.blockKey,true)
 local controls=self.controls and self.controls()
 if controls then pcall(function()controls:Disable() end) end
 for _,c in w.body:GetChildren()do if c:IsA('GuiObject') then c.Visible=false end end
 -- (Nov 26, Ryan: 'MINIMAL MINIMAL MINIMAL text' / 'adjust the UIs to account for it') the windows have no title or
 -- instruction rows at all - the job fills the window right under the close button
 local done=win.Done;done.Visible=false;done.GroupTransparency=1
 -- one uniform scale so the whole window fits any screen
 local vp=workspace.CurrentCamera.ViewportSize
 -- (Dec 13 uiscale, Ryan: 'make sure UI is scaled the SAME') one rule on every device: the 1280x720 look (1.08) kept in
 -- proportion to the screen (HudScale.Global), never more than 85% x 81% of the screen so it always fits
 win.WindowScale.Scale=math.max(.45,math.min(1.08*HudScale.Global(vp),vp.X*.85/win.Size.X.Offset,vp.Y*.81/win.Size.Y.Offset))
 g.Enabled=true
 win.GroupTransparency=1;win.Position=UDim2.new(.5,0,.5,10);g.Dim.BackgroundTransparency=1
 TweenService:Create(win,EASE,{GroupTransparency=0,Position=UDim2.fromScale(.5,.5)}):Play()
 TweenService:Create(g.Dim,EASE,{BackgroundTransparency=.4}):Play()
 w.scope:Add(win.Close.Activated:Connect(function()self:Close(true) end))
 if o.build then local ok,err=pcall(o.build,w,w.body);if not ok then warn('[ElevatorHorror] job window: '..tostring(err)) end end
 -- gamepad: start with a control selected so the D-pad / stick can move between them
 if UIS.PreferredInput==Enum.PreferredInput.Gamepad then
  local first=nil;if o.first then local ok,r=pcall(o.first,w.body);if ok then first=r end end
  task.defer(function()if self.window==w then GuiService.SelectedObject=first or win.Close end end)
  w.scope:Add(function()if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(win) then GuiService.SelectedObject=nil end end)
 end
 self:_Sound('beep',.4,1.3)
 if o.opened then pcall(o.opened,w) end
 return w
end
function JobWindow:Close(cancel,instant)
 local w=self.window;if not w then return end
 self:_Set(nil)
 if cancel and not w.done then local r=self:_Remote();if r then r:FireServer('Cancel',w.id,w.serial) end end
 self.player:SetAttribute('EHLoreOpen',false);self.input:SetBlocked(self.blockKey,false)
 local controls=self.controls and self.controls()
 if controls then pcall(function()controls:Enable() end) end
 w.scope:Destroy()
 local g=w.gui;local win=w.win
 if instant then g.Enabled=false;return end
 self._closeSerial=(self._closeSerial or 0)+1;local s=self._closeSerial
 -- (Dec 5) one smooth eased fade (.4 s) that ends fully clear; the gui is switched off only once it has
 local FADE=TweenInfo.new(.4,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut)
 local tw=TweenService:Create(win,FADE,{GroupTransparency=1,Position=UDim2.new(.5,0,.5,8)});tw:Play()
 TweenService:Create(g.Dim,FADE,{BackgroundTransparency=1}):Play()
 tw.Completed:Connect(function()if self._closeSerial==s and not self.window then g.Enabled=false end end)
end
function JobWindow:Success(w,answer)
 if w.done then return end
 w.done=true
 local r=self:_Remote();if r then r:FireServer('Done',w.id,w.serial,answer) end
 self:_Sound('good',.55,1)
 -- (Dec 5, Ryan: 'remove the job complete - just do the noise and fade the task out') no card: the sound, a beat, and
 -- the window fades all the way out
 task.delay(.35,function()if self.window==w then self:Close(false) end end)
end
------------------------------------------------------------------ helpers the jobs share
function JobWindow.Pressed(input)return input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch end
-- a button that repeats while held (the +/- and < > buttons)
function JobWindow.Repeater(w,b,step)
 local holding=false
 w.scope:Add(b.MouseButton1Down:Connect(function()
  holding=true;step()
  task.delay(.35,function()while holding and not w.done and b.Parent do step();task.wait(.06) end end)
 end))
 w.scope:Add(b.MouseButton1Up:Connect(function()holding=false end))
 w.scope:Add(b.MouseLeave:Connect(function()holding=false end))
 w.scope:Add(function()holding=false end)
end
-- relative drags: only the movement of the pointer/finger is used, never its absolute position, so
-- the controls track exactly on every device and inset (notches, top bar, scaled windows)
function JobWindow.Dragger(w,target,onDelta)
 local active=nil;local last=nil
 w.scope:Add(target.InputBegan:Connect(function(input)
  if JobWindow.Pressed(input) and not w.done then active=input;last=input.Position end
 end))
 w.scope:Add(UIS.InputChanged:Connect(function(input)
  if not active then return end
  if input.UserInputType==Enum.UserInputType.MouseMovement or (input.UserInputType==Enum.UserInputType.Touch and input==active) then
   local d=input.Position-last;last=input.Position
   if d.Magnitude>0 then onDelta(Vector2.new(d.X,d.Y)) end
  end
 end))
 w.scope:Add(UIS.InputEnded:Connect(function(input)
  if active and (input==active or input.UserInputType==Enum.UserInputType.MouseButton1) then active=nil end
 end))
end
return table.freeze(JobWindow)
