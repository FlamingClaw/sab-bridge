--id:1797554800000
--to:trashgame6o9
local G, LP = getgenv(), game:GetService("Players").LocalPlayer
local R = game:GetService("ReplicatedStorage").Remotes
local HS = game:GetService("HttpService")
local function pd() local s = LP:GetAttribute("PetsData") if type(s) ~= "string" then return nil end local ok, t = pcall(HS.JSONDecode, HS, s) return ok and t or nil end
local function tn() local d = pd() local t = d and d.teams return t and t[1] and t[1].name end
print(B.me, "PetsData type:", type(LP:GetAttribute("PetsData")), "| team1 now:", tostring(tn()), "| len", tostring(tn() and #tostring(tn()) or -1))
pcall(R.PetRequest.InvokeServer, R.PetRequest, "teamRename", {index = 1, name = "\255"})
task.wait(0.5)
print(B.me, "after 255 -> team1:", tostring(tn()), "| len", tostring(tn() and #tostring(tn()) or -1))
print(B.me, "settings now:", tostring(LP:GetAttribute("SavedSettings")))
pcall(R.SaveSetting.FireServer, R.SaveSetting, "GraphicsMode", workspace)
task.wait(0.6)
print(B.me, "after GraphicsMode<-workspace:", tostring(LP:GetAttribute("SavedSettings")))
pcall(R.SaveSetting.FireServer, R.SaveSetting, "SoundEffects", "\255")
task.wait(0.6)
print(B.me, "after SoundEffects<-255:", tostring(LP:GetAttribute("SavedSettings")))
print(B.me, "done")
