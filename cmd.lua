--id:1795408345533
local B = ...
local ph = game.Players.LocalPlayer.PlayerScripts.LocalScript.PetHandler
for _, nm in ipairs({ "PlotPets", "Animator" }) do
    local ok, src = pcall(decompile, ph[nm]) B.post("ph_" .. nm, ok and src or "fail")
end
print("ok")
