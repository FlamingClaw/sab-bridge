--id:1795403134222
local B = ...
local hits = {}
for _, s in ipairs(game.Players.LocalPlayer.PlayerScripts:GetDescendants()) do
    if s:IsA("ModuleScript") or s:IsA("LocalScript") then
        local ok, b = pcall(getscriptbytecode, s)
        if ok and type(b) == "string" and (b:find("CampfireCall", 1, true) or b:find("NightSeats", 1, true) or b:find("LogSeat", 1, true)) then
            hits[#hits + 1] = s:GetFullName()
            local ok2, src = pcall(decompile, s)
            B.post("cf_" .. s.Name, ok2 and src or "fail")
        end
    end
end
print(table.concat(hits, "\n"))
local nc = workspace.NightCampfire
print("campfire at", nc:GetPivot().Position, "me at", game.Players.LocalPlayer.Character:GetPivot().Position)
