--id:1798117640596
--to:o_oFlame3,FlamedYou2
local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB local LP=game.Players.LocalPlayer
local ns=workspace:FindFirstChild("NightSeats") local ends={}
for _,o in ipairs({workspace,game.ReplicatedStorage,game.Lighting}) do for k,v in pairs(o:GetAttributes()) do if tostring(k):find("ight") or tostring(k):find("amp") or tostring(k):find("eather") then ends[#ends+1]=k.."="..tostring(v) end end end
print(B.me,os.date("%H:%M:%S"),"fire",tostring(ns~=nil),"camp",tostring(T.campFirst),"seat",tostring(SAB.CF.seat()~=nil),"ARon",tostring(LP:GetAttribute("AutoRollOn")),"paused",tostring(LP:GetAttribute("AutoRollPaused")),"boost",tostring(LP:GetAttribute("CampfireBoost")),"waxing",tostring(LP:GetAttribute("WaxingCount")),"attrs",table.concat(ends,","))
local seen,last,n={},nil,0 local t0=os.clock() local fire=ns~=nil local fend
while os.clock()-t0<50 do local p=T.padName() if p~=last then last=p n=n+1 seen[#seen+1]=("%.0f:%s"):format(os.clock()-t0,tostring(p):gsub("Butter","")) end if fire and not workspace:FindFirstChild("NightSeats") then fire=false fend=os.date("%H:%M:%S") end task.wait(0.2) end
print(" pad changes",n,"fire ended",tostring(fend),"now",os.date("%H:%M:%S"),"seat",tostring(SAB.CF.seat()~=nil),table.concat(seen," "):sub(1,700))
print(" dp",T.dp.pulls,"paused",tostring(LP:GetAttribute("AutoRollPaused")),"reason",tostring(SAB.S.reason))
