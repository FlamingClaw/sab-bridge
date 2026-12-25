--id:1798203803299
--to:o_oFlame3,Trashgame6o9o,trashgame6o9,FlamedYou2,Lightning_God121,PINKYSAYSG
local G=getgenv() if B.me=="Trashgame6o9o" and G.GLX then G.GLX.stop("manual") task.wait(1) local LP=game.Players.LocalPlayer print("stopped luck",LP:GetAttribute("LuckPercent"),"gp",tostring(G.SAB_GLAZEPLACE),"gl",tostring(G.SAB_GLAZELEAD),"want restored",tostring(G.SAB.IX.want==G.GLX.want0)) else print("x") end
local r=game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State",nil) local c={}
for _,e in ipairs(r.state.entries) do local k=e.name.."/"..tostring(e.glaze) c[k]=(c[k] or 0)+1 end
for _,e in ipairs(r.state.stored) do local k="st:"..e.name.."/"..tostring(e.glaze) c[k]=(c[k] or 0)+(e.count or 1) end
local o={} for k,v in pairs(c) do if k:find("Frosted") or k:find("RainbowBelt") or k:find("Smores") or k:find("DinoN") or k:find("FruityC") or k:find("Mooncake") then o[#o+1]=k.."="..v end end table.sort(o)
local LP=game.Players.LocalPlayer
print(table.concat(o," ")) print("chg",tostring(LP:GetAttribute("GlazeCharges")),"weather",tostring(workspace:GetAttribute("Weather")))
