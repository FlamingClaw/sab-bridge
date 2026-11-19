--id:1795073664412
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 145591 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 145591 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(6)
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local hrp = LP.Character.HumanoidRootPart
SAB.HX.skip = {} -- let it look at every wax again, to see a help from inside a butter
print("Ghost", SAB.CFG.Ghost, "helpable now", #SAB.HX.list())
local n0 = #SAB.logAll
local ys = {}
for i = 1, 45 do
  task.wait(1)
  local inside = ""
  if SAB.PF.hold then
    for _, w in ipairs(SAB.HX.list()) do end
    local p = hrp.Position
    for _, plot in ipairs(workspace.Plots:GetChildren()) do
      for _, s in ipairs(plot:FindFirstChild("WaxStations") and plot.WaxStations:GetChildren() or {}) do
        local ph = s:FindFirstChild("SquishyPlaceHolder")
        if ph and (ph.Position - p).Magnitude < 1 then inside = "(in " .. plot.Name .. "/" .. s.Name .. ")" end
      end
    end
  end
  ys[#ys+1] = ("%.0f%s%s"):format(hrp.Position.Y, SAB.PF.hold and "" or "^", inside)
end
print("y each second:", table.concat(ys, " "))
for i = n0 + 1, #SAB.logAll do print(SAB.logAll[i]) end
print("health", LP.Character.Humanoid.Health, "| HX", SAB.HX.msg)
