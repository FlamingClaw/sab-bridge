--id:1797562449562
--to:trashgame6o9
local g = getfenv(0)
pcall(function() getgenv().print("[Bridge test A] getgenv print") end)
pcall(function() getrenv().print("[Bridge test B] getrenv print") end)
pcall(function() getrenv().warn("[Bridge test C] getrenv warn") end)
pcall(function() game:GetService("TestService"):Message("[Bridge test D] TestService") end)
out(B.me, "sent 4 tests")
