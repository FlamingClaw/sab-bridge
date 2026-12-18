--id:1797554900000
--to:trashgame6o9
local G, LP = getgenv(), game:GetService("Players").LocalPlayer
local R = game:GetService("ReplicatedStorage").Remotes
local HS = game:GetService("HttpService")
local function pd() local s = LP:GetAttribute("PetsData") if type(s) ~= "string" then return nil end local ok, t = pcall(HS.JSONDecode, HS, s) return ok and t or nil end
local function tn() local d = pd() local t = d and d.teams return t and t[1] and t[1].name end
print(B.me, "CTRL team1 before:", tostring(tn()))
pcall(R.PetRequest.InvokeServer, R.PetRequest, "teamRename", {index = 1, name = "ZZZ"})
task.wait(1)
print(B.me, "CTRL after ZZZ:", tostring(tn()))
print(B.me, "CTRL settings before:", tostring(LP:GetAttribute("SavedSettings")))
pcall(R.SaveSetting.FireServer, R.SaveSetting, "GraphicsMode", "Low")
task.wait(1)
print(B.me, "CTRL after GraphicsMode=Low:", tostring(LP:GetAttribute("SavedSettings")))
pcall(R.PetRequest.InvokeServer, R.PetRequest, "teamRename", {index = 1, name = "\255\255\255\255"})
task.wait(1)
print(B.me, "POISON team1:", tostring(tn()), "| len", tostring(tn() and #tostring(tn()) or -1))
pcall(R.SaveSetting.FireServer, R.SaveSetting, "GraphicsMode", "\255\255")
task.wait(1)
print(B.me, "POISON settings:", tostring(LP:GetAttribute("SavedSettings")))
print(B.me, "done")
