--id:1795171153131
local B = ...
if getgenv().SABP then pcall(getgenv().SABP.kill) getgenv().SABP = nil print("pass farmer stopped on this account") end
for _, n in ipairs({ "clear_teleport_queue", "cleartpqueue", "clearqueueonteleport", "clear_queue_on_teleport" }) do
  local f = getgenv()[n] or (getfenv and getfenv()[n]) if type(f) == "function" then pcall(f) print("cleared teleport queue via", n) end
end
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 148953 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 148953 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(8)
local SAB = getgenv().SAB
local fps0 = SAB.PF.fps
SAB.PF.bases(true)
task.wait(12)
local n = 0 for _ in pairs(SAB.PF.unseen) do n = n + 1 end
print("hidden on other bases:", n, "| fps before", math.floor(fps0), "after", math.floor(SAB.PF.fps))
SAB.PF.paint()
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
SAB.U.cfgName.Text = "apple pie" tap(SAB.U.cfgSave)
print("config:", SAB.U.cfgMsg.Text, "| HideBases", SAB.CFG.HideBases, "| helpable now", #SAB.HX.list())
