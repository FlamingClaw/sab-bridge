--id:1798521389145
--to:Trashgame6o9o
-- closes THIS client on purpose, to see whether Real opens it again (send it to ONE alt; the user must know)
local T = getgenv().SAB_TEAM
print(B.me, "v" .. T.version, "hands", tostring(T.offBlock()), "server", T.serverKind())
if T.role == "main" then print("not on the main") return end
if T.offBlock() then print("busy, send it again") return end
print("closing in 5 s") task.delay(5, function() T.closeMe("test") end)
