#!/bin/bash
# usage: mk_churn_reboot.sh <sab-farm commit SHA> -> /tmp/churn_reboot.lua
# A full CHURN reload: altboot alone does NOT reload a running CHURN (G.SAB exists), so SAB_Farm.lua at
# the SHA first (it kills the running one), then altboot (team.lua, bridge). Risky with nobody home:
# prefer a live patch of the one function (see allhuge.lua) and let the new CHURN load at the next rejoin.
SHA="$1"; [ -z "$SHA" ] && { echo "need a SHA"; exit 1; }
cat > /tmp/churn_reboot.lua <<LUA
local G = getgenv()
G.SAB_ALT_BOOT = nil
local base = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/$SHA/"
task.spawn(function()
  pcall(function() loadstring(game:HttpGet(base .. "SAB_Farm.lua"))() end)
  pcall(function() loadstring(game:HttpGet(base .. "altboot.lua"))() end)
end)
local t0 = os.clock()
while not G.SAB_ALT_BOOT and os.clock() - t0 < 120 do task.wait(1) end
task.wait(20)
local SAB, T = G.SAB, G.SAB_TEAM
print(B.me, "boot", G.SAB_ALT_BOOT and "ok" or "TIMEOUT", "| team v" .. tostring(T and T.version), "| running", tostring(SAB and SAB.S.running))
LUA
echo "/tmp/churn_reboot.lua -> $SHA"
