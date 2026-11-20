--id:1795167387359
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-pass/main/SAB_Pass.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 28090 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 28090 then print("GitHub still serves", #src) return end
loadstring(src)()
task.wait(8)
local S = getgenv().SABP
print("loaded from GitHub:", S.VERSION, "| msg", S.P.msg, "| rank", S.PASS.st and S.PASS.st.rank)
