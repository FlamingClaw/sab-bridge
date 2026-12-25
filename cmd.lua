--id:1798204581575
--to:PINKYSAYSG
if B.me~="PINKYSAYSG" then return end
local G=getgenv() local LP=game.Players.LocalPlayer local RunS=game:GetService("RunService")
local SPS=game:GetService("ScriptProfilerService") local c=G.MEMOFFC
local PPS=game:GetService("ProximityPromptService")
local function ep() for _,x in ipairs(getconnections(PPS.PromptShown)) do local ok,s=pcall(debug.info,x.Function,"s") if ok and type(s)=="string" and s:find("ExpressivePrompts",1,true) then return x end end end
local function prof(sec) local got local cn=SPS.OnNewData:Connect(function(_,j) got=got or j end) SPS:ClientStart(LP,1000)
  local n=0 local busy=0 local tP local a=RunS.PreRender:Connect(function() tP=os.clock() end) local b=RunS.Heartbeat:Connect(function() if tP then local s=tP task.defer(function() busy=busy+os.clock()-s n=n+1 end) end end)
  local sh=G.MEMSHOW.n local t0=os.clock() task.wait(sec) local dt=os.clock()-t0 a:Disconnect() b:Disconnect() SPS:ClientStop(LP) SPS:ClientRequestData(LP) local t1=os.clock() while not got and os.clock()-t1<8 do task.wait(0.2) end cn:Disconnect()
  if not got then return "no data",{} end local D=game:GetService("HttpService"):JSONDecode(got) local by={} local tot=0
  for _,f in ipairs(D.Functions) do local s=tostring(f.Source) s=s:gsub("^Players%.[^%.]+%.PlayerScripts%.","") by[s]=by[s] or 0 end
  -- self time from nodes
  local self={} for _,nd in ipairs(D.Nodes) do local d=nd.Duration or nd.TotalDuration or 0 local k=0 for _,ch in ipairs(nd.Children or nd.NodeIds or {}) do local x=D.Nodes[ch] if x then k=k+(x.Duration or x.TotalDuration or 0) end end for _,fid in ipairs(nd.FunctionIds or {}) do end nd._s=d-k end
  local l={} for _,f in ipairs(D.Functions) do l[#l+1]={f.TotalDuration/1000/dt,tostring(f.Source):gsub("^Players%.[^%.]+%.PlayerScripts%.","")..":"..tostring(f.Line).." "..tostring(f.Name)} end table.sort(l,function(x,y) return x[1]>y[1] end)
  local seam=0 for _,x in ipairs(l) do if x[2]:find("Seam",1,true) or x[2]:find("ExpressivePrompts",1,true) then seam=seam+x[1] end end
  return ("busy/frame %.2f ms fps %.1f prompts shown %d seam total(incl) %.2f ms/s"):format(busy*1000/math.max(n,1),n/dt,G.MEMSHOW.n-sh,seam),l end
local e=ep() local h1,l1=prof(14) print("UI OFF",h1) for i=1,28 do if l1[i] then print(("   %.2f %s"):format(l1[i][1],l1[i][2])) end end
if e then e:Enable() end local h2,l2=prof(14) print("UI ON",h2) for i=1,40 do if l2[i] and (l2[i][2]:find("Seam",1,true) or l2[i][2]:find("Expressive",1,true) or i<10) then print(("   %.2f %s"):format(l2[i][1],l2[i][2])) end end
if e then e:Disable() end
