--id:1798322046191
--to:Lightning_God121,trashgame6o9,FlamedYou2,PINKYSAYSG,o_oFlame3
-- one time, by hand (user Dec 26 15:42): buy ONE Free Finish Wax with guild points, use it on the longest wax
local G=getgenv() local T,LP=G.SAB_TEAM,game.Players.LocalPlayer local S=G.SAB.S local r=game.ReplicatedStorage.Remotes.ClanRequest
if G.SAB_FW1226=="used" or (G.SAB_FW1226 and B.me~="Lightning_God121") then print(B.me,"already done:",G.SAB_FW1226) return end
if T.tr.active or T.campFirst then print(B.me,"busy (trade/campfire) - nothing done") return end
local function state() local ok,a,b=pcall(function() return r:InvokeServer("state") end) return type(b)=="table" and b or type(a)=="table" and (a.data or a) or {} end
local best,e for _,st in ipairs(S.plot.WaxStations:GetChildren()) do local x=tonumber(st:GetAttribute("PourEnd")) if st:GetAttribute("HasSquishy") and x and (not e or x>e) then best,e=st,x end end
local ph=best and best:FindFirstChild("SquishyPlaceHolder") local at=ph and ph:FindFirstChild("FinishWaxAttachment") local pr=at and at:FindFirstChild("FinishWaxPrompt")
if not pr then print(B.me,"no button on the longest station - nothing done") return end
local function free() return pr.Parent~=nil and pr.Enabled and pr.ActionText=="Free Finish Wax" end
local d=state() local p0=d.points local how="had one already"
if not free() then
  local it for _,x in ipairs(d.shop and d.shop.daily or {}) do if x.id=="d_finish" then it=x end end
  if not (it and it.kind=="finish" and tonumber(it.price)==120 and not it.bought and not it.locked and (tonumber(p0) or 0)>=120) then print(B.me,"item not as expected - nothing bought") return end
  G.SAB_FW1226="bought, not used"
  local ok,v=pcall(function() return r:InvokeServer("buy","d_finish") end)
  if not (ok and type(v)=="table" and v.ok) then print(B.me,"shop said no",tostring(type(v)=="table" and (v.reason or v.text) or v)) return end
  how="bought" local t=os.clock() repeat task.wait(0.2) until free() or os.clock()-t>6
end
if not free() then print(B.me,"button says",pr.ActionText,"- NOT pressed; points",p0,"->",tostring(state().points)) return end
local nm,left,id=T.waxName(best),math.floor((e-workspace:GetServerTimeNow())/60),best:GetAttribute("PourId")
local nr=G.SAB_NOROBUX.n
S.running=false
local h=LP.Character:FindFirstChildOfClass("Humanoid") if h and h.Sit then pcall(function() game.ReplicatedStorage.Remotes.LeaveSeat:FireServer() end) h.Sit=false task.wait(0.4) end
local hrp=LP.Character:FindFirstChild("HumanoidRootPart")
for try=1,3 do hrp.CFrame=CFrame.new(at.WorldPosition+Vector3.new(0,2,4)) task.wait(0.6)
  if pr.Parent and free() and best:GetAttribute("PourId")==id then pcall(fireproximityprompt,pr) end
  local t=os.clock() repeat task.wait(0.2) until best:GetAttribute("PourId")~=id or not best:GetAttribute("HasSquishy") or os.clock()-t>4
  if best:GetAttribute("PourId")~=id or not best:GetAttribute("HasSquishy") then break end end
S.running=true
local done=best:GetAttribute("PourId")~=id or not best:GetAttribute("HasSquishy") if done then G.SAB_FW1226="used" end
local lab={} for _,p in ipairs(S.plot.WaxStations:GetDescendants()) do if p.Name=="FinishWaxPrompt" then lab[p.ActionText]=true end end local l="" for k in pairs(lab) do l=l..k.."/" end
print(B.me,how,done and "USED" or "not used","station",best.Name,tostring(nm),left.." min saved","points",p0,"->",tostring(state().points),"button now",l,"robux guard",nr,"->",G.SAB_NOROBUX.n,"held",tostring(LP:GetAttribute("SquishyEquipped")))
