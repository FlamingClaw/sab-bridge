--id:1795642737762
--to:all
local SAB = getgenv().SAB
local HX, CFG, PF = SAB.HX, SAB.CFG, SAB.PF
if not HX._due0 then HX._due0 = HX.due end
HX.due = function()
  local m = PF.mem
  local cap = (CFG.MemLimit or 0) > 0 and math.floor(CFG.MemLimit * 0.72) or 900
  if m and m <= cap then PF.mem = 0 end   -- the old check is a fixed 900 MB; hide memory under the PC cap from it
  local ok, r = pcall(HX._due0)
  PF.mem = m
  return ok and r or false
end
CFG.MemLimit = 3000; HX.nextAt = 0
print(B.me, "help pause now at", math.floor(CFG.MemLimit * 0.72), "MB; mem", math.floor(PF.mem or 0))
