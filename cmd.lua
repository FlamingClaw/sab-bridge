--id:1798203066071
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP,RS=game.Players.LocalPlayer,game:GetService("ReplicatedStorage") local a={} for k,x in pairs(LP:GetAttributes()) do if k:find("Present") then a[#a+1]=k.."="..tostring(x) end end
local v={} for _,o in ipairs({RS:FindFirstChild("PresentsVisit"),RS,workspace}) do for k,x in pairs(o and o:GetAttributes() or {}) do if tostring(k):find("Present") or o.Name=="PresentsVisit" then v[#v+1]=o.Name.."."..k.."="..tostring(x) end end end
print(B.me,math.floor(workspace:GetServerTimeNow()),table.concat(a," "),"|",table.concat(v," "))
