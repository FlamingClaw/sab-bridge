--id:1798203765457
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local tx={}
for _,x in ipairs(SAB.S.plot.WaxStations:GetChildren()) do if x:GetAttribute("HasSquishy") then for _,d in ipairs(x:GetDescendants()) do if d:IsA("ProximityPrompt") and d.Name=="FinishWaxPrompt" then tx[d.ActionText]=(tx[d.ActionText] or 0)+1 end end end end
local o={} for k,v in pairs(tx) do o[#o+1]=k.."="..v end
print(LP.Name,"FinishCredits",LP:GetAttribute("FinishCredits"),"all",LP:GetAttribute("FinishAllCredits"),table.concat(o,","),"waxing",LP:GetAttribute("WaxingCount"))
local m={} for _,s in ipairs(SAB.logAll) do local l=s:lower() if l:find("finish") then m[#m+1]=s end end print(table.concat(m," | "):sub(1,400))
