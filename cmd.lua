--id:1798324607070
--to:o_oFlame3
-- one time (Dec 26): the main's last ~106 wraps to the free Huge Reindeer (300), spare plain Mooncakes only
local G=getgenv() local T,LP,RS=G.SAB_TEAM,game.Players.LocalPlayer,game.ReplicatedStorage local S=G.SAB.S local r=RS.Remotes.WrappingAction
local tw=os.clock() while (LP:GetAttribute("SquishyEquipped") or "")~="" and os.clock()-tw<40 do task.wait(0.2) end if B.me~="o_oFlame3" or T.tr.active or T.campFirst or (LP:GetAttribute("SquishyEquipped") or "")~="" then print(B.me,"busy - nothing done",tostring(LP:GetAttribute("SquishyEquipped"))) return end
local st=r:InvokeServer("state") local need=300-(tonumber(st.wrapped) or 300) local row for _,x in ipairs(st.rows or {}) do if x.name=="MooncakeButter" and (x.glaze==nil or x.glaze=="") then row=x end end
if need<=0 or not row or row.count<need+100 then print(B.me,"nothing to do",need,row and row.count) return end
T.wrap.at=os.clock()+600 T.home.at=os.clock()+70
local hrp=LP.Character.HumanoidRootPart local door,bd for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("ProximityPrompt") and d.Name=="EnterPrompt" and d:FindFirstAncestor("ChristmasWorkshopDoor") then local p=d.Parent local pos=p:IsA("Attachment") and p.WorldPosition or p.Position local m=(pos-hrp.Position).Magnitude if not bd or m<bd then door,bd=d,m end end end
if not door then print(B.me,"no door") return end
S.running=false local n,why,tries=0,"",0 local t0=os.clock()
local ok,e=pcall(function()
  if G.SAB.PF and G.SAB.PF.hold then pcall(G.SAB.PF.unpin,true) end
  local h=LP.Character:FindFirstChildOfClass("Humanoid") if h.Sit then RS.Remotes.LeaveSeat:FireServer() h.Sit=false task.wait(0.4) end
  local p=door.Parent hrp.CFrame=CFrame.new((p:IsA("Attachment") and p.WorldPosition or p.Position)+Vector3.new(0,1,3)) task.wait(0.6) fireproximityprompt(door)
  local t=os.clock() repeat task.wait(0.3) until LP:GetAttribute("InWorkshop")==true or os.clock()-t>8
  if LP:GetAttribute("InWorkshop")~=true then why="did not get in" return end task.wait(1)
  local C=workspace.ChristmasWorkshop.Spots.Conveyor hrp=LP.Character.HumanoidRootPart hrp.CFrame=CFrame.new(C.Position+Vector3.new(4,3,0)) task.wait(3)
  while n<need and os.clock()-t0<50 do local a=math.min(25,need-n) local ok2,res=pcall(function() return r:InvokeServer("wrap",{name="MooncakeButter",glaze="",amount=a}) end)
    if not(ok2 and type(res)=="table" and res.ok) and tostring(type(res)=="table" and res.text):find("Table") and (tries or 0)<4 then tries=(tries or 0)+1
      local q={} for _,x in ipairs(workspace.ChristmasWorkshop.Spots:GetChildren()) do q[#q+1]=x.Name..":"..math.floor((x.Position-LP.Character.HumanoidRootPart.Position).Magnitude) end why="spots "..table.concat(q," ")
      local spot=workspace.ChristmasWorkshop.Spots:FindFirstChild("Table") or workspace.ChristmasWorkshop.Spots:FindFirstChild("WrappingTable") or C LP.Character.HumanoidRootPart.CFrame=CFrame.new(spot.Position+Vector3.new(4,3,0)) task.wait(2) a=0 res={ok=true} ok2=true end
    if not(ok2 and type(res)=="table" and res.ok) then why=tostring(type(res)=="table" and (res.text or res.reason) or res) break end n=n+a task.wait(1.1) end
end)
S.running=true T.home.at=0
print(B.me,"wrapped",n,"of",need,why,ok and "" or tostring(e),"total",tostring(LP:GetAttribute("GiftsWrapped")),"ready",tostring(LP:GetAttribute("WrapReady")),math.floor(os.clock()-t0).." s")
