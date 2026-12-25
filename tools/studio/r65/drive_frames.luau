-- Playtest, Client: frame times while the drive runs, in 2 s windows. Global flag NOHL (first line replaced) takes the Highlight out of Workspace.
local NOHL=false
local RS,ST=game:GetService('RunService'),game:GetService('Stats') local out=game.ReplicatedStorage:FindFirstChild('BWDriveFrames') or Instance.new('StringValue') out.Name='BWDriveFrames' out.Value='' out.Parent=game.ReplicatedStorage
local t0,w0=os.clock(),os.clock() local f,s={},{0,0,0,0} local moved=0
local cn cn=RS.RenderStepped:Connect(function(dt)
 if NOHL then for _,h in workspace:GetChildren() do if h:IsA('Highlight') then h.Parent=game.Players.LocalPlayer.PlayerGui moved+=1 end end end
 f[#f+1]=dt*1000 s[1]+=ST.SceneDrawcallCount s[2]+=ST.SceneTriangleCount s[3]+=ST.ShadowsDrawcallCount s[4]+=ST.ShadowsTriangleCount
 if os.clock()-w0>=2 then table.sort(f) local n=#f local y=workspace.Runtime.DescentEnvironment:FindFirstChild('SurfaceYard')
  out.Value..=string.format('%.0f %s med %.1f max %.0f fps %.0f dc %d tri %.2f sdc %d sh %.2f mv%d\n',os.clock()-t0,(y and y:GetAttribute('ArrivalDriveAt')) and 'DRIVE' or '-',f[n//2+1],f[n],n/(os.clock()-w0),s[1]/n,s[2]/n/1e6,s[3]/n,s[4]/n/1e6,moved) f,s={},{0,0,0,0} w0=os.clock() end
 if os.clock()-t0>75 then cn:Disconnect() end end) return 'watching'
