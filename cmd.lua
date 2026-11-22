--id:1795358714609
local B = ...
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local plot = SAB.S.plot
local holder = plot:FindFirstChild("RolledSquishy")
local bpart = plot:FindFirstChild("RolledSquishyPlaceHolder", true)
local bp = bpart and bpart:FindFirstChild("BuyPrompt", true)
local out, t0 = {}, nil
local function T() return t0 and ("%5.2f"):format(os.clock() - t0) or "  pre" end
local function L(s) out[#out + 1] = T() .. " " .. s end
local conns = {}
local function on(sig, f) conns[#conns + 1] = sig:Connect(f) end
local nlog = #SAB.logAll
local watching = false
on(holder.ChildAdded, function(m) if m.Name:find("Sushi") and not watching then watching, t0 = true, os.clock() L("pad: " .. m.Name .. " appeared | bp.Enabled " .. tostring(bp and bp.Enabled)) end end)
if bp then on(bp:GetPropertyChangedSignal("Enabled"), function() if watching then L("BuyPrompt.Enabled -> " .. tostring(bp.Enabled)) end end) end
on(LP.AttributeChanged, function(a) if watching and a ~= "PetsData" then L("plr attr " .. a .. " = " .. tostring(LP:GetAttribute(a))) end end)
if bpart then on(bpart.AttributeChanged, function(a) if watching then L("pad attr " .. a .. " = " .. tostring(bpart:GetAttribute(a))) end end) end
local R = game.ReplicatedStorage.Remotes
for _, r in ipairs(R:GetChildren()) do if r:IsA("RemoteEvent") and (r.Name:find("Roll") or r.Name:find("Buy") or r.Name:find("Notify") or r.Name:find("Squishy")) then on(r.OnClientEvent, function(...) if watching then local a = {} for i, v in ipairs({ ... }) do a[i] = tostring(v) end L("event " .. r.Name .. "(" .. table.concat(a, ", "):sub(1, 120) .. ")") end end) end end
local tStart = os.clock()
while os.clock() - tStart < 400 do
  task.wait(0.1)
  if watching then
    for i = nlog + 1, #SAB.logAll do L("FARM " .. SAB.logAll[i]) end
    nlog = #SAB.logAll
    if os.clock() - t0 > 22 then break end
  else nlog = #SAB.logAll end
end
for _, c in ipairs(conns) do c:Disconnect() end
print(watching and table.concat(out, "\n") or "no Sushi rolled in 400 s")
