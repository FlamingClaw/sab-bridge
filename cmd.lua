--id:1796709855957
--to:FlamedYou2
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP, RS = game.Players.LocalPlayer, game:GetService("ReplicatedStorage")
local function mine() local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and type(st) == "table" and (st.data or st) or {} return ((d.gw or {}).derby or {}).mine end
local m0, p0, h0 = mine(), T.dp.pulls, SAB.HX.n
local R = {}
local t0 = os.clock()
while os.clock() - t0 < 50 do
  local r = tostring(SAB.S.busyText ~= "" and SAB.S.busyText or SAB.S.reason):sub(1, 40)
  R[r] = (R[r] or 0) + 1
  task.wait(0.5)
end
local L = {} for k, v in pairs(R) do L[#L + 1] = v .. "x " .. k end table.sort(L)
print(B.me, "50s: derby +", (mine() or 0) - (m0 or 0), "pulls +", T.dp.pulls - p0, "helps +", SAB.HX.n - h0, "| ", table.concat(L, " ; "))
