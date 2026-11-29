#!/bin/bash
# usage: mk_decompile.sh <script name under PlayerScripts/PlayerGui>  -> /tmp/dec.lua
# sends: decompile it into the executor workspace (SAB/dec_<name>.txt). Then fetch it with
# /tmp/decget.lua (written too) and rebuild locally:
#   br.sh /tmp/decget.lua 50 o_oFlame3 | grep -o "CHUNK[0-9]*.*" | sort | sed 's/^CHUNK[0-9]*\s*//' \
#     | python3 -c "import sys; print(''.join(l.rstrip('\n') for l in sys.stdin).replace('\\\\n','\n'))" > out.lua
N="$1"
cat > /tmp/dec.lua <<LUA
local LP = game.Players.LocalPlayer
local s = LP.PlayerScripts:FindFirstChild("$N", true) or LP.PlayerGui:FindFirstChild("$N", true)
local src = (s and type(decompile) == "function") and select(2, pcall(decompile, s)) or "not found / no decompile"
pcall(writefile, "SAB/dec_$N.txt", tostring(src))
print(B.me, "$N", s and s:GetFullName() or "?", #tostring(src), "chars")
LUA
cat > /tmp/decget.lua <<LUA
local s = readfile("SAB/dec_$N.txt")
local n = 0
for i = 1, #s, 3000 do n = n + 1 print(("CHUNK%02d"):format(n), (s:sub(i, i + 2999):gsub("\n", "\\\\n"))) end
LUA
echo "/tmp/dec.lua + /tmp/decget.lua"
