#!/bin/bash
# usage: mk_team_reload.sh <sab-farm commit SHA> [hold]  -> /tmp/team_reload.lua
# hold = the main's pet trading stays OFF after the load (check work/petplan2.lua, then send petgo.lua)
SHA="$1"; HOLD="$2"
[ -z "$SHA" ] && { echo "need a SHA"; exit 1; }
{
echo "pcall(function() loadstring(game:HttpGet(\"https://raw.githubusercontent.com/FlamingClaw/sab-farm/$SHA/team.lua\"))() end)"
echo "local T = getgenv().SAB_TEAM"
[ "$HOLD" = "hold" ] && echo 'if B.me == "o_oFlame3" then T.pet.auto = false end'
echo "task.wait(8)"
echo 'print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))'
} > /tmp/team_reload.lua
echo "/tmp/team_reload.lua -> $SHA ${HOLD}"
