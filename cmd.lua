--id:1795642450850
--to:all
local LP = game:GetService("Players").LocalPlayer
local id = "?"
pcall(function() id = (getthreadidentity or getidentity or get_thread_identity)() end)
local hasRF = pcall(function() return LP.RequestFriendship end)
print(B.me, "identity", id, "RequestFriendship readable", hasRF)
for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
  if p ~= LP then
    local ok, f = pcall(function() return LP:IsFriendsWith(p.UserId) end)
    print("friends with", p.Name, ok and f)
  end
end
