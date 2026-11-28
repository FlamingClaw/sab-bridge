--id:1795862169266
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local SI = require(game:GetService("ReplicatedStorage").Modules.SquishyInfo)
local C = SAB.CFG
local ws = SAB.S.plot:FindFirstChild("WaxStations")
local wax = {}
for _, s in ipairs(ws:GetChildren()) do
  if s:GetAttribute("HasSquishy") then
    local nm = "?"
    for _, d in ipairs(s:GetDescendants()) do if d:IsA("Model") and SI[d.Name] then nm = d.Name:gsub("Butter$", "") break end end
    wax[nm] = (wax[nm] or 0) + 1
  end
end
local wl = {} for n, c in pairs(wax) do wl[#wl+1] = c .. " " .. n end table.sort(wl)
local P, Cn = T.pass, T.clan
local df = SI.DragonfruitButter
print(B.me, "mode:", T.mode, "| NoWax", tostring(C.NoWax), "WaxOk", tostring(C.WaxOk and "sushi"), "| inc", LP:GetAttribute("IncomePerSecond"), "| cash", LP:FindFirstChild("MoneyValue") and LP.MoneyValue.Value,
  "| pass r" .. tostring(P.rank) .. " " .. tostring(P.points) .. " open " .. tostring(P.open), "| guild", Cn.inClan and (Cn.done .. "/" .. Cn.n) or "none", "| waxing:", table.concat(wl, ", "),
  B.me == "o_oFlame3" and ("| Dragonfruit " .. tostring(df and df.rarity) .. " " .. tostring(df and df.income)) or "", "| pets:", T.pet.msg, "| lim:", T.lim.msg)
