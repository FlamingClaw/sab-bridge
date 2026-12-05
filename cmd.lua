--id:1796497661644
--to:trashgame6o9
local h = game:GetService("LogService"):GetLogHistory()
local o = {}
for i = math.max(1, #h - 40), #h do o[#o + 1] = tostring(h[i].messageType):gsub("Enum.MessageType.Message", "") .. ": " .. tostring(h[i].message):sub(1, 200) end
print(B.me, #h, "\n" .. table.concat(o, "\n"))
