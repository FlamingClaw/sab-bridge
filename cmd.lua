--id:1795359895942
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 165099 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 165099 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(12)
local SAB = getgenv().SAB
local C = SAB.CFG
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
for _, n in ipairs({ "Goldfish", "Capybara" }) do
  local w = C.Pets[n] or {}
  w.b, w.w, w.f = true, true, 7
  C.Pets[n] = w
end
pcall(SAB.PX.paintAll)
print("PetBuy", C.PetBuy, "PetWish", C.PetWish, "AutoFuse", C.AutoFuse, "AutoBuild", C.AutoBuild, "| Calm", C.Calm, "FpsCap", C.FpsCap)
SAB.U.cfgName.Text = "dotonbori sushi" tap(SAB.U.cfgSave) task.wait(1)
print("config:", SAB.U.cfgMsg.Text)
local raw = readfile("SAB/configs/dotonbori sushi.txt")
print("saved:", raw:match("P|Goldfish|[%w]*"), raw:match("P|Capybara|[%w]*"), raw:match("B|Calm|%d"), raw:match("N|FpsCap|%d+"))
local n0 = #SAB.logAll
task.wait(240)
for i = n0 + 1, #SAB.logAll do local l = SAB.logAll[i] if l:find("ROLL") or l:find("BOUGHT") or l:find("WAXED") or l:find("buy") or l:find("ADOPT") or l:find("WISH") or l:find("FUSED") then print(" ", l) end end
print("running", SAB.S.running, "| reason", SAB.S.reason)
