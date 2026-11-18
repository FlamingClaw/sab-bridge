--id:1794963862971
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes.PetRequest
local HS = game:GetService("HttpService")
local function data() return HS:JSONDecode(LP:GetAttribute("PetsData")) end
local d0 = data()
print("before: teams", #d0.teams, "equipped", table.concat(d0.equipped, ","))
local r = R:InvokeServer("teamNew")
task.wait(0.6)
local d1 = data()
print("teamNew ->", B.ser(r, 2))
print("after: teams", #d1.teams)
for i, tm in ipairs(d1.teams) do print("  team", i, tm.name, table.concat(tm.pets or {}, ",")) end
