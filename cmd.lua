--id:1798320880369
--to:all
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local st=S.S.plot.WaxStations:GetChildren()[1] local a={} for k,v in pairs(st:GetAttributes()) do a[#a+1]=k.."="..tostring(v):sub(1,40) end table.sort(a) print(B.me,table.concat(a," "))
print("  gifts",(tostring(LP:GetAttribute("GuildPetGifts")):gsub("\n"," ; ")))
local ok,pets=pcall(function() local o={} for _,p in ipairs(S.FU.worn and S.FU.worn() or {}) do o[#o+1]=tostring(p.variant or "").." "..tostring(p.name) end return table.concat(o,"+") end) print("  worn",ok,pets)
local k={} for n,v in pairs(S.FU) do if type(v)~="function" then k[#k+1]=n end end table.sort(k) print("  FUkeys",table.concat(k,","):sub(1,300))
print("  TM",S.TM.cur,"guildwax",tostring(LP:GetAttribute("GuildPerkWax")),"now",workspace:GetServerTimeNow())
