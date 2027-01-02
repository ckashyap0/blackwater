--!nonstrict
local root=script.Parent
if root:GetAttribute("BootstrapState")~=nil then
	warn("[ElevatorHorror] Duplicate client startup prevented")
	return
end
root:SetAttribute("BootstrapState","Starting")
local runner
local alive=true
local ok,err=xpcall(function()
	local ReplicatedStorage=game:GetService("ReplicatedStorage")
	local Players=game:GetService("Players")
	local gameRoot=ReplicatedStorage:WaitForChild("Game")
	assert(gameRoot,"Missing Game root")
	local Shared=gameRoot:WaitForChild("Shared")
	assert(Shared,"Missing Shared root")
	-- Wait for required descendants as well as roots before any eager module require.
	local function need(parent,name)
		local child=parent:WaitForChild(name)
		assert(child,"Missing replicated dependency: "..parent.Name.."."..name)
		return child
	end
	local configFolder=need(Shared,"Config")
	local utilities=need(Shared,"Utilities")
	local contracts=need(Shared,"Contracts")
	need(Shared,"Constants")
	for _,name in {"GameConfig","MovementConfig","InputConfig"} do need(configFolder,name) end
	for _,name in {"Lifecycle","CleanupScope","TableUtil","Validation"} do need(utilities,name) end
	for _,name in {"ServiceContract","RunContract","NetworkContract","CharacterContract"} do need(contracts,name) end
	-- Parents may replicate before their ModuleScript children on live clients.
 for _,name in {"GameConfig","MovementConfig","InputConfig","PlaceConfig","ImmersionConfig","Level5","Level4","Level3","Level2","Level1","CosmeticsConfig","Cinematics","FX"}do need(configFolder,name)end
 for _,name in {"CleanupScope","TableUtil","Validation","Lifecycle","SprintModel","SpectatorPolicy","IntroTimeline","RouteGuide","HeldItemMotion","ObjectiveVisibility","MobileLayout","FloorRefs","SoundFade","AuthoredGui","ControlLock","ScreenFade","HudReveal","CrawlState","SinkCurve","KnockSignal","RadioLine","MartyGrey","WorkInput","Cinematic","MobilePerf","SetPieceFX"}do need(utilities,name)end
 for _,name in {"ServiceContract","RunContract","NetworkContract","CharacterContract"}do need(contracts,name)end
 local controllers=need(root,"Controllers")
 for _,name in {"StateController","InterfaceController","InputController","MovementController","CameraController","InteractionController","LightingTiersController","EquipmentController","SurvivalController","PartyController","ArrivalController","FixtureController","ImmersionController","ObjectiveController","LoreController","CrouchPoseController","MechanismController","HazardController","AtmosphereController","VentScrewController","CosmeticsController","CrawlController","ControlRoomController","AssetWarmupController","UiScaleController","FiltrationController","ClearwellController","BlackWaterController","SetPieceController","ReviveOfferController","CoinPopController","SpookController","F3WindowController"}do need(controllers,name)end
 local Config=require(configFolder.GameConfig)
	local Constants=require(Shared.Constants)
	local Lifecycle=require(Shared.Utilities.Lifecycle)
	local player=Players.LocalPlayer
	local playerGui=player:WaitForChild("PlayerGui")
	assert(playerGui,"Missing PlayerGui")
	local network=gameRoot:WaitForChild("Network")
	assert(network,"Missing Network")
	for _,name in Constants.RemoteNames do
		local remote=network:WaitForChild(name)
		assert(remote and remote:IsA("RemoteEvent"),"Missing RemoteEvent "..name)
	end
	local StateController=require(root.Controllers.StateController)
	local InterfaceController=require(root.Controllers.InterfaceController)
	local InputController=require(root.Controllers.InputController)
	local MovementController=require(root.Controllers.MovementController)
	local CameraController=require(root.Controllers.CameraController)
	local InteractionController=require(root.Controllers.InteractionController)
	local LightingTiersController=require(root.Controllers.LightingTiersController) -- (R51) device lighting tiers
	local EquipmentController=require(root.Controllers.EquipmentController)
	local SurvivalController=require(root.Controllers.SurvivalController)
	local PartyController=require(root.Controllers.PartyController)
	local ArrivalController=require(root.Controllers.ArrivalController)
	local FixtureController=require(root.Controllers.FixtureController)
	local ImmersionController=require(root.Controllers.ImmersionController)
 local ObjectiveController=require(root.Controllers.ObjectiveController)
 local LoreController=require(root.Controllers.LoreController)
 local CrouchPoseController=require(root.Controllers.CrouchPoseController)
 local MechanismController=require(root.Controllers.MechanismController)
 local HazardController=require(root.Controllers.HazardController)
 local AtmosphereController=require(root.Controllers.AtmosphereController)
 local VentScrewController=require(root.Controllers.VentScrewController)
 local CosmeticsController=require(root.Controllers.CosmeticsController)
 local CrawlController=require(root.Controllers.CrawlController)
 local ControlRoomController=require(root.Controllers.ControlRoomController)
 local AssetWarmupController=require(root.Controllers.AssetWarmupController)
 local UiScaleController=require(root.Controllers.UiScaleController)
 local FiltrationController=require(root.Controllers.FiltrationController)
local ClearwellController=require(root.Controllers.ClearwellController)
 local BlackWaterController=require(root.Controllers.BlackWaterController) -- (R45) Floor 3 black water, torch snuff, grey face
 local SetPieceController=require(root.Controllers.SetPieceController)
 local ReviveOfferController=require(root.Controllers.ReviveOfferController) -- (Nov 22 e) the revive screen after you die
 local CoinPopController=require(root.Controllers.CoinPopController) -- (Nov 22 f) +coins pop-up and sound
 local SpookController=require(root.Controllers.SpookController) -- (Nov 30) the Spook Token button
 local F3WindowController=require(root.Controllers.F3WindowController) -- (Dec 14 f3windows) Floor 3's pop-up job windows
	local diagnostics=game:GetService("RunService"):IsStudio() and root or nil
	local state=StateController.new(network,player,diagnostics)
	runner=Lifecycle.new({state,InputController.new(player,playerGui),
		MovementController.new(player,playerGui),CameraController.new(player),InteractionController.new(player,playerGui),LightingTiersController.new(player),
		EquipmentController.new(player),SurvivalController.new(player,playerGui),PartyController.new(player,playerGui),ArrivalController.new(player,playerGui),FixtureController.new(),ImmersionController.new(player),ObjectiveController.new(player,playerGui),LoreController.new(player,playerGui),CrouchPoseController.new(player),MechanismController.new(),HazardController.new(player),AtmosphereController.new(player),VentScrewController.new(player),CosmeticsController.new(player),CrawlController.new(player),ControlRoomController.new(player,playerGui),AssetWarmupController.new(player),InterfaceController.new(playerGui),UiScaleController.new(playerGui),FiltrationController.new(player,playerGui),ClearwellController.new(player),BlackWaterController.new(player,playerGui),SetPieceController.new(player),ReviveOfferController.new(player,playerGui),CoinPopController.new(player,playerGui),SpookController.new(player,playerGui),F3WindowController.new(player,playerGui)})
	runner:Start()
	task.spawn(function()require(need(utilities,'ButtonPress')).Start(playerGui)end) -- (Dec 23e) every button dips and clicks when pressed
	script.Destroying:Connect(function() alive=false;runner:Destroy() end)
	root:SetAttribute("ConnectionState","Connecting")
 task.spawn(function()
  local attempts=0
  while alive and root.Parent and not state:GetSnapshot()do
   attempts+=1;state:SendReady();task.wait(attempts<6 and .4 or attempts<15 and 1 or 3)
  end
  if alive and root.Parent then root:SetAttribute("ConnectionState","Ready")end
 end)
	root:SetAttribute("BuildVersion",Constants.BuildVersion)
	root:SetAttribute("BootstrapState","Running")
	print("[ElevatorHorror] Client foundation ready ("..Constants.BuildVersion..")")
end,debug.traceback)
if not ok then
    alive=false
	if runner then runner:Destroy() end
	root:SetAttribute("BootstrapState","Failed")
	warn("[ElevatorHorror] Client startup failed: "..tostring(err))
end