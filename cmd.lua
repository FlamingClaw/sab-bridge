--id:1795366659538
local B = ...
local m = game.Players.LocalPlayer.PlayerScripts.LocalScript.SquishyHandler
local ok, src = pcall(decompile, m)
B.post("src_SquishyHandler", ok and src or "fail")
print(ok, ok and #src)
