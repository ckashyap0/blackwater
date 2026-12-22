--!nonstrict
-- (Dec 14, voice agent) MARTY'S VOICE ON FLOOR 3. Between the landing and the booth you never SEE him outside a chase
-- (Dec 21 R53), so what you hear is most of his presence. Two dread beats (once a run each, ScareLedger spacing, never in a hunt/cut/critical job):
--   laugh  a quiet laugh from somewhere near and UP (he lives on the roof slab here), never in front of you
--   hum    his low tuneless hum, close behind one ear, while you are alone
-- Takes: Utilities.MartyVoice (Takes/ - licensed stand-ins until the originals are uploaded).
local RS=game:GetService('ReplicatedStorage')
local Voice=require(RS.Game.Shared.Utilities.MartyVoice)
local Fear=require(RS.Game.Shared.Utilities.MartyFear)
local function above(ctx)
	local cam=workspace.CurrentCamera;if not cam then return nil end
	local r=ctx.root();local base=r and r.Position or cam.CFrame.Position
	-- behind-left/right of where you look, 6-11 studs out, up under the roof (a ray stops it at the slab)
	local look=cam.CFrame.LookVector;local flat=Vector3.new(look.X,0,look.Z);flat=flat.Magnitude>.1 and flat.Unit or Vector3.new(0,0,-1)
	local ang=math.rad((ctx.rng:NextNumber()<.5 and -1 or 1)*ctx.rng:NextNumber(110,160))
	local dir=CFrame.fromAxisAngle(Vector3.yAxis,ang):VectorToWorldSpace(flat)
	local p=base+dir*ctx.rng:NextNumber(6,11)
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={ctx.player.Character};rp.RespectCanCollide=true
	local hit=workspace:Raycast(p,Vector3.new(0,14,0),rp)
	return hit and (hit.Position-Vector3.new(0,1.2,0)) or (p+Vector3.new(0,7,0))
end
return {
	{id='laugh',kind='S',variants={'near','far'},weights={near=2,far=1},
		-- untimed: once it may play (90 s into the floor), each poll (~4/s) has a small chance, so ~1 min on average
		canRun=function(ctx) return ctx.now()-(ctx.attr('ActivatedAt') or ctx.now())>90 and ctx.sinceHook()>25
			and ctx.rng:NextNumber()<.004 and Voice.Calm(ctx.floor,20) end,
		run=function(ctx,variant)
			local spot=above(ctx);if not spot then return false end
			if not ctx.claim() then return false end
			Fear.Duck(2,.45) -- the room hushes a moment first
			if not ctx.wait(.4) then return true end
			local s=Voice.Play('laugh',{at=spot,near=variant=='far' and 6 or 3,far=variant=='far' and 60 or 32,vol=variant=='far' and 1.1 or .85})
			if s and variant=='far' then local rv=Instance.new('ReverbSoundEffect');rv.DecayTime=1.8;rv.WetLevel=-8;rv.DryLevel=-2;rv.Parent=s end
			ctx.log('laugh',variant,s and s.Name)
			return 4
		end},
	{id='hum',kind='S',
		canRun=function(ctx) return ctx.now()-(ctx.attr('ActivatedAt') or ctx.now())>150 and ctx.sinceHook()>30
			and ctx.rng:NextNumber()<.003 and ctx.alone() and Voice.Calm(ctx.floor,25) end,
		run=function(ctx)
			if not ctx.claim() then return false end
			Fear.Duck(3.2,.4)
			if not ctx.wait(.5) then return true end
			local s=Voice.Play('hum',{move=3.4,vol=.9})
			ctx.log('hum',s and s.Name)
			return 4
		end},
}
