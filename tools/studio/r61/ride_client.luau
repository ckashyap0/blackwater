-- samples the player's own view (camera untouched) once the lift moves; ReplicatedStorage.BWRideOut
local S=game:GetService('Stats') local RS=game:GetService('RunService') game.Players.LocalPlayer.ReplicationFocus=nil
local out=Instance.new('StringValue') out.Name='BWRideOut' out.Parent=game.ReplicatedStorage
local n,sum,fr,t0,rows=0,{0,0,0,0,0,0},{},os.clock(),{}
RS:BindToRenderStep('BWRide',4000,function(dt) n+=1 fr[n]=dt local v={S.SceneTriangleCount,S.ShadowsTriangleCount,S.SceneDrawcallCount,S.ShadowsDrawcallCount,S.RenderCPUFrameTime,S.RenderGPUFrameTime} for i,x in v do sum[i]+=x end
 if os.clock()-t0>=5 then table.sort(fr) table.insert(rows,string.format('%d s: n%d med%.2f p99 %.2f tri%.2fM sh%.2fM dc%d sdc%d cpu%.2f gpu%.2f y%.0f floors %d',#rows*5,n,fr[math.ceil(n/2)]*1000,fr[math.ceil(n*.99)]*1000,sum[1]/n/1e6,sum[2]/n/1e6,sum[3]/n,sum[4]/n,sum[5]/n*1000,sum[6]/n*1000,workspace.CurrentCamera.CFrame.Y,#workspace.Runtime.DescentEnvironment:GetChildren())) out.Value=table.concat(rows,'\n') n,sum,fr,t0=0,{0,0,0,0,0,0},{},os.clock() end end)
return 'riding'
