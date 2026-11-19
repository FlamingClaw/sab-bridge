--id:1795072093979
local B = ...
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local hum = LP.Character.Humanoid
local hrp = LP.Character.HumanoidRootPart
local R = game.ReplicatedStorage.Remotes.ClanRequest
local function st(tag) local sw = hum.SeatPart and hum.SeatPart:FindFirstChild("SeatWeld") print(tag, "seat", hum.SeatPart and hum.SeatPart.Name, "weld", sw ~= nil, "pos", hrp.Position, "boost", LP:GetAttribute("CampfireBoost")) end
-- find candidates: skipped "Walk up" waxes still helpable by the game's rules
local cands = {}
for id, why in pairs(SAB.HX.skip) do if why:find("Walk") then cands[id] = true end end
local list = {}
for _, plot in ipairs(workspace.Plots:GetChildren()) do
  local ws = plot:FindFirstChild("WaxStations")
  for _, s in ipairs(ws and ws:GetChildren() or {}) do
    local id = s:GetAttribute("PourId")
    if id and cands[id] then SAB.HX.skip[id] = nil local ok = SAB.HX.can(s, SAB.PX.srv()) SAB.HX.skip[id] = "Walk up (test)" if ok then list[#list+1] = s end end
  end
end
print("candidates", #list)
while SAB.S.busy do task.wait(0.1) end
SAB.S.busy = true
st("start")
local home = hrp.CFrame
for i = 1, math.min(3, #list) do
  local s = list[i]
  local ph = s.SquishyPlaceHolder
  local piv = s:GetPivot().Position
  print("station", s:GetFullName(), "placeholder", ph.Position, "size", ph.Size, "pivot", piv, "dist ph-pivot", (ph.Position - piv).Magnitude)
  hrp.CFrame = CFrame.new(ph.Position + Vector3.new(0, ph.Size.Y / 2 + 3, 0))
  task.wait(0.5)
  st("  on top")
  local ok, r = pcall(function() return R:InvokeServer("help", s:GetAttribute("PourOwner"), tonumber(s.Name)) end)
  print("  help on top:", ok, B.ser(r, 1):gsub("\n", " "))
  task.wait(1.7)
end
hrp.CFrame = home
task.wait(0.5)
st("back")
SAB.S.busy = false
