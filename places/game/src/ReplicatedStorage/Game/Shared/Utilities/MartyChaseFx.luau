--!nonstrict
-- MARTY'S CHASE - what you FEEL (Nov 29, Ryan: 'for Marty's chase... add something more maybe?'). The audio side is
-- in Utilities.MartyFloor4; this is the screen side, from chase-design research (Outlast 2's chases: the pursuer
-- must feel close even when he isn't; near misses and setbacks keep it from going flat):
--   * every footfall of his within ~18 studs kicks your view a little - harder the closer he is
--   * tunnel vision: the nearer he gets the more the colour drains and the contrast hardens
--   * the near miss: at arm's length while you are still sprinting, he swipes for you (MartyFloor4 drives his arms
--     with Lunge()) - a whoosh and a jolt; the real catch is still the server's call
-- Client only. Step(dist) every frame of the chase, Footfall(dist) on each of his steps, Clear() when it ends.
-- (Dec 11, R48) REALISM: his weight through the floor. Set false for the screen-only chase.
--   * inside ~8 studs each footfall is also a very low, dull thud (felt more than heard)
--   * the near miss narrows your hearing for a moment (the plant beds dip, nothing new gets louder)
--   * render clock capped at 1/30 s like every other custom clock
local REALISM=true
local RunService=game:GetService('RunService')
local Lighting=game:GetService('Lighting')
local M={}
local close,kick,jolt=0,0,0
local grade=nil
local bound=false
local lastStep,lastDuck=-999,-999
local Fear=nil -- (REALISM) Utilities.MartyFear, loaded on first use; false = it failed, stay silent
local function fear()
	if Fear==nil then
		local ok,m=pcall(function() return require(game:GetService('ReplicatedStorage').Game.Shared.Utilities.MartyFear) end)
		Fear=ok and m or false
	end
	return Fear or nil
end
local function ensure()
	if not grade or not grade.Parent then grade=Instance.new('ColorCorrectionEffect');grade.Name='MartyChaseGrade';grade.Parent=Lighting end
	if bound then return end
	bound=true
	RunService:BindToRenderStep('BlackwaterMartyChaseFx',Enum.RenderPriority.Camera.Value+5,function(dt)
		dt=math.min(dt,REALISM and 1/30 or .1)
		kick=kick*math.exp(-dt*14);jolt=jolt*math.exp(-dt*9)
		if grade then grade.Saturation=-.42*close;grade.Contrast=.12*close;grade.Brightness=-.03*close end
		local cam=workspace.CurrentCamera;if not cam then return end
		if cam.CameraType==Enum.CameraType.Scriptable then return end -- (a cutscene owns the camera: no kicks)
		local t=os.clock()
		local a=kick*math.rad(.9)+jolt*math.rad(2.4)
		if a>1e-4 then
			cam.CFrame=cam.CFrame*CFrame.Angles(math.sin(t*41)*a*.6-a*.4,math.sin(t*37)*a*.5,math.sin(t*29)*a*.35)
		end
	end)
end
-- dist: how far he is from you (studs), every frame he is chasing
function M.Step(dist,dt)
	ensure()
	local want=math.clamp(1-(dist-5)/30,0,1)
	close+=(want-close)*(1-math.exp(-(dt or 1/60)*3))
end
function M.Footfall(dist)
	if dist<18 then kick=math.max(kick,math.clamp(1-(dist-3)/15,0,1)) end
	if REALISM and dist<8 and os.clock()-lastStep>.22 then
		lastStep=os.clock()
		local F=fear()
		if F then
			local k=math.clamp(1-(dist-2)/6,0,1)
			pcall(function()
				local s=F.Cue('whomp',{vol=.18+.12*k,speed=.83,muffle=false,life=1.2,fadeAfter=.5,fadeTime=.4})
				if s then local eq=Instance.new('EqualizerSoundEffect');eq.LowGain=0;eq.MidGain=-8;eq.HighGain=-20;eq.Parent=s end
			end)
		end
	end
end
function M.Jolt()
	jolt=1
	if REALISM and os.clock()-lastDuck>4 then
		lastDuck=os.clock()
		local F=fear()
		if F then pcall(F.Duck,.3,.45) end
	end
end
function M.Clear()
	close=0;kick=0;jolt=0;lastStep=-999
	if grade then grade.Saturation=0;grade.Contrast=0;grade.Brightness=0 end
end
return M
