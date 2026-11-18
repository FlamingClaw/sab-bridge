--id:1794964649048
local B = ...
local LP = game.Players.LocalPlayer
local d = game:GetService("HttpService"):JSONDecode(LP:GetAttribute("PetsData"))
print("owned", #d.pets, "/", d.maxOwned)
local inTeam = {}
for _, t in ipairs(d.teams) do for _, id in ipairs(t.pets) do inTeam[id] = (inTeam[id] and inTeam[id] .. "," or "") .. t.name end end
for _, p in ipairs(d.pets) do print(p.id, (p.variant ~= "" and "Big " or "") .. p.name, p.nickname or "", inTeam[p.id] or "") end
local SAB = getgenv().SAB
print("farm:", SAB ~= nil, SAB and SAB.S.config, "AutoRoll", SAB and SAB.CFG.AutoRoll, "Rejoin", SAB and SAB.CFG.Rejoin, "AutoStart", SAB and SAB.CFG.AutoStart, "Crates", SAB and SAB.CFG.Crates, "Collect", SAB and SAB.CFG.Collect, "SellJunk", SAB and SAB.CFG.SellJunk)
print("autoexec installed:", pcall(readfile, "autoexec/SAB_autoload.lua") and isfile("autoexec/SAB_autoload.lua"))
local ok, ae = pcall(readfile, "autoexec/SAB_autoload.lua") print(ok and ae:sub(1, 300) or "none")
print("autoload:", pcall(readfile, "SAB/autoload.txt") and readfile("SAB/autoload.txt"))
