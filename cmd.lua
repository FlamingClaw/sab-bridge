--id:1794960631077
local B = ...
local G = getgenv()
local RS = game:GetService("ReplicatedStorage")
local R = RS.Remotes
local LP = game.Players.LocalPlayer
if B.S.crateConn then pcall(function() B.S.crateConn:Disconnect() end) end
local log = {}
local function L(...) local t={} for i=1,select("#",...) do local v=select(i,...) t[i]=type(v)=="table" and B.ser(v,4,40) or tostring(v) end log[#log+1]=string.format("%.2f ", os.clock()) .. table.concat(t," ") B.post("crate", table.concat(log,"\n")) end
L("watcher up; farm running:", tostring(G.SAB ~= nil), "plot", LP:GetAttribute("PlotNumber"))
local function prompt()
  local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
  return plot.CrateStand.Spot.PromptAttachment.CratePrompt, plot
end
local function dist()
  local p, plot = prompt()
  local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
  return hrp and math.floor((hrp.Position - plot.CrateStand.Spot.Position).Magnitude) or -1
end
-- watch farm/game calls to CrateAction (with results)
if not B.S.crateHook then
  B.S.crateHook = true
  local old
  old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    local m = getnamecallmethod()
    if m == "InvokeServer" and rawequal(self, R.CrateAction) and not checkcaller() then
      local args = {...}
      local res = {old(self, ...)}
      task.spawn(L, "GAME/FARM CrateAction", B.ser(args,3,10), "->", B.ser(res,3,20), "dist", dist())
      return unpack(res)
    end
    return old(self, ...)
  end))
end
local tested = {}
local busy = false
B.S.crateConn = R.CrateUpdate.OnClientEvent:Connect(function(data, win, prize)
  L("CrateUpdate", data and data.name, data and data.title, "opened", data and data.opened, "price", data and data.price, "win", win, "prize", prize, "dist", dist())
  if data and data.name == "PicnicCrate" and not data.opened and not win and not busy and not tested[data] then
    tested[data] = true
    busy = true
    task.spawn(function()
      task.wait(0.3)
      local ok, r = pcall(function() return R.CrateAction:InvokeServer("open") end)
      L("TEST1 direct open ->", ok, r, "dist", dist())
      if ok and type(r) == "table" and r.ok then busy = false return end
      local p = prompt()
      L("prompt enabled", p.Enabled, "maxdist", p.MaxActivationDistance)
      local ok2, e2 = pcall(fireproximityprompt, p)
      L("TEST2 fireproximityprompt from afar ->", ok2, e2)
      task.wait(1.5)
      ok, r = pcall(function() return R.CrateAction:InvokeServer("open") end)
      L("TEST2 open after prompt ->", ok, r)
      if ok and type(r) == "table" and r.ok then busy = false return end
      local oldD = p.MaxActivationDistance
      p.MaxActivationDistance = 1e6
      ok2, e2 = pcall(fireproximityprompt, p)
      L("TEST3 prompt with big local distance ->", ok2, e2)
      task.wait(1.5)
      p.MaxActivationDistance = oldD
      ok, r = pcall(function() return R.CrateAction:InvokeServer("open") end)
      L("TEST3 open after ->", ok, r)
      busy = false
    end)
  end
end)
print("crate watcher installed")
