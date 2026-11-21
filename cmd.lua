--id:1795289923762
local B = ...
local LP = game.Players.LocalPlayer
local hits = {}
local roots = { LP.PlayerScripts, LP.PlayerGui, game.ReplicatedStorage }
local n = 0
for _, root in ipairs(roots) do
  for _, s in ipairs(root:GetDescendants()) do
    if s:IsA("LocalScript") or s:IsA("ModuleScript") then
      local ok, src = pcall(decompile, s)
      n = n + 1
      if ok and type(src) == "string" and (src:find("BuyStackSlots") or src:find("BuyFloor") or src:find("RedeemCode") or src:find("Huge")) then
        hits[#hits + 1] = s:GetFullName()
        B.post("hit_" .. s.Name, src)
      end
    end
  end
end
print("scanned", n, "hits:", table.concat(hits, "\n"))
local plot
for _, p in ipairs(workspace.Plots:GetChildren()) do if p:GetAttribute("Owner") == LP.UserId or p:GetAttribute("OwnerId") == LP.UserId then plot = p end end
plot = plot or (getgenv().SAB and getgenv().SAB.S.plot)
if plot then local a = {} for k, v in pairs(plot:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end print("plot attrs:", table.concat(a, " "))
  local fl = {} for _, c in ipairs(plot:GetChildren()) do if c.Name:find("Floor") then fl[#fl + 1] = c.Name end end print("floor children:", table.concat(fl, " ")) end
