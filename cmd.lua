--id:1794963835000
local B = ...
local LP = game.Players.LocalPlayer
local raw = LP:GetAttribute("PetsData")
local d = game:GetService("HttpService"):JSONDecode(raw)
local keys = {} for k, v in pairs(d) do keys[#keys+1] = k .. "(" .. typeof(v) .. (typeof(v) == "table" and ("#" .. #v) or "") .. ")" end
print(table.concat(keys, " "))
print("raw teams part:", raw:match('"teams":%b[]') or raw:match('"teams":[^,]*'))
local ok, Data = pcall(function() return require(LP.PlayerScripts.LocalScript.PetHandler.Data) end)
if ok then local okg, st = pcall(Data.get, LP) print("Data.get teams:", okg and st and st.teams and #st.teams) end
local logs = getgenv().SAB and getgenv().SAB.U.log.Text
print("farm log:\n" .. tostring(logs))
