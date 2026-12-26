--id:1798325262023
--to:all
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local d=game:GetService("HttpService"):JSONDecode(LP:GetAttribute("PetsData")) local c={} for _,p in ipairs(d.pets) do local n=p.variant.." "..p.name if n:find("Snail") or n:find("Swan") or n:find("Tricer") or n:find("Elephant") then c[n]=(c[n] or 0)+1 end end
local o={} for k,v in pairs(c) do o[#o+1]=k.."="..v end table.sort(o)
local eq={} for _,p in ipairs(d.pets) do for _,e in ipairs(d.equipped or {}) do if e==p.id then eq[#eq+1]=p.name end end end
print(B.me,os.date("%H:%M:%S"),table.concat(o," "),"EQ",table.concat(eq,"+"),"TM",S.TM.cur,"passReady",LP:GetAttribute("ChristmasPassReady"),"flakesTotal",LP:GetAttribute("SnowflakesTotal"),"flakes",LP:GetAttribute("Snowflakes"),"GP",LP:GetAttribute("GoldenPulls"),"glzch",LP:GetAttribute("GlazeCharges"),"wrap",T.wrap.msg,"placed",T.dw.placed)
