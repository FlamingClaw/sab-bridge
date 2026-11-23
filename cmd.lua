--id:1795408791081
local SAB = getgenv().SAB
local Wk = SAB.PF.walker()
local all = SAB.PF.walkers(Wk)
local n, walking, adopt, byName = 0, 0, 0, {}
for w in pairs(all) do
    n = n + 1
    if w.target then walking = walking + 1 end
    local bb = w.model and w.model:FindFirstChild("Body") and w.model.Body:FindFirstChild("PetBillboard")
    local tl = bb and bb:FindFirstChild("TimerLabel", true)
    if tl and tostring(tl.Text):find("'s plot!", 1, true) then adopt = adopt + 1 end
    byName[w.model.Name] = (byName[w.model.Name] or 0) + 1
end
local L = {} for k, v in pairs(byName) do L[#L + 1] = k .. "=" .. v end table.sort(L)
print(("walkers %d (walking %d, adoptions on the way %d) | PetModels %d | patched %s"):format(n, walking, adopt, #workspace.PetModels:GetChildren(), tostring(SAB.PF.wkOld ~= nil)))
print(table.concat(L, " "))
local pp = {}
for _, p in ipairs(game.Players:GetPlayers()) do pp[#pp + 1] = p.Name end
print("players", #pp)
