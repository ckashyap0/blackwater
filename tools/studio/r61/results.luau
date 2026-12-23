for i=1,80 do local s=workspace:GetAttribute('BWMeasureState') if s~='running' then break end task.wait(3) end
task.wait(1)
local H=game:GetService('HttpService') local r={}
for line in game.ReplicatedStorage.BWMeasureOut.Value:gmatch('[^\n]+') do local d=H:JSONDecode(line) table.insert(r,d) end
if r[1] and r[#r].kind=='scan' then table.sort(r,function(a,b) return a.tris+a.shTris>b.tris+b.shTris end) end
local o={tostring(workspace:GetAttribute('BWMeasureState'))..' '..#r}
for i=1,math.min(#r,26) do local d=r[i]
 o[#o+1]=string.format('%s %s n%d med%.2f p99 %.2f fps%.0f cpu%.2f gpu%.2f tri%.2fM sh%.2fM dc%d sdc%d L%d/%d tex%.0f mem%.0f p%.0f,%.0f,%.0f l%.2f,%.2f,%.2f',d.floor,d.spot,d.n,d.med,d.p99,d.fps,d.cpu*1000,d.gpu*1000,d.tris/1e6,d.shTris/1e6,d.draw,d.shDraw,d.lights,d.shadowLights,d.tex or 0,d.mem,d.pos[1],d.pos[2],d.pos[3],d.look[1],d.look[2],d.look[3]) end
return table.concat(o,'\n')
