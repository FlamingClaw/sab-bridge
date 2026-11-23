--id:1795408421915
local plr = game.Players.LocalPlayer
local Wk = require(plr.PlayerScripts.LocalScript.PetHandler.Walker)
local ups = debug.getupvalues(Wk.destroy)
local walkers = {}
for _, u in ipairs(ups) do
    if type(u) == "table" then
        for k in pairs(u) do if type(k) == "table" and rawget(k, "model") ~= nil and rawget(k, "position") ~= nil then walkers[k] = true end end
    end
end
local n, moving, adopt, pen = 0, 0, 0, 0
local sp = game:GetService("ReplicatedStorage").PetMeadowSpawns
for w in pairs(walkers) do
    n = n + 1
    if w.target then moving = moving + 1 end
    local bb = w.model and w.model:FindFirstChild("Body") and w.model.Body:FindFirstChild("PetBillboard")
    local tl = bb and bb:FindFirstChild("TimerLabel", true)
    if tl and tl.Text:find("'s plot!", 1, true) then adopt = adopt + 1 end
end
print(("walkers %d | walking %d | adoption walks (\"to X's plot!\") %d | PetModels %d | pen spawns %d"):format(n, moving, adopt, #workspace.PetModels:GetChildren(), #sp:GetChildren()))
