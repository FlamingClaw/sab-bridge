--id:1798321983725
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local a={} for k,v in pairs(LP:GetAttributes()) do local l=k:lower() if l:find("finish") or l:find("credit") then a[#a+1]=k.."="..tostring(v) end end
local S=getgenv().SAB.S local c={} local ex for _,st in ipairs(S.plot.WaxStations:GetChildren()) do for _,p in ipairs(st:GetDescendants()) do if p.Name=="FinishWaxPrompt" then local k=p.ActionText.."/"..tostring(p.Enabled).."/"..p.ObjectText c[k]=(c[k] or 0)+1 ex=p end end end
local o={} for k,v in pairs(c) do o[#o+1]=k.." x"..v end
print(B.me,table.concat(a," "),"| buttons:",table.concat(o,"; "),"| wax gui credits")
local r=game.ReplicatedStorage.Remotes.ClanRequest local ok,x,y=pcall(function() return r:InvokeServer("state") end) local d=type(y)=="table" and y or type(x)=="table" and (x.data or x) or {}
for k,v in pairs(d) do if type(v)~="table" and tostring(k):lower():find("cred") or tostring(k):lower():find("finish") then print("   ",k,tostring(v)) end end
if type(d.stats)=="table" then local q={} for k,v in pairs(d.stats) do q[#q+1]=k.."="..tostring(v) end print("    stats",table.concat(q," "):sub(1,300)) end
for _,v in ipairs(LP:GetDescendants()) do if v:IsA("ValueBase") and (v.Name:lower():find("finish") or v.Name:lower():find("credit")) then print("    value",v:GetFullName(),tostring(v.Value)) end end
for _,g in ipairs(LP.PlayerGui:GetDescendants()) do if g:IsA("TextLabel") and g.Visible and (g.Text:lower():find("free finish") or g.Text:lower():find("finish wax")) then print("    gui",g:GetFullName():sub(-90),g.Text:sub(1,80)) end end
