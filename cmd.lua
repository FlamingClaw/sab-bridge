--id:1797279561898
--to:FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o,o_oFlame3
local r = game.ReplicatedStorage.Remotes.EditStack
local ok, v = pcall(function() return r:InvokeServer("State", nil) end)
local st = ok and v and v.state
if not st then print(B.me, "no state") return end
local m, mg, other = 0, 0, 0
for _, e in ipairs(st.entries) do if tostring(e.name) == "MooncakeButter" then m = m + 1 if (e.glaze or "") ~= "" then mg = mg + 1 end else other = other + 1 end end
local sm, smg = 0, 0
for _, e in ipairs(st.stored or {}) do if tostring(e.name) == "MooncakeButter" then sm = sm + (e.count or 1) if (e.glaze or "") ~= "" then smg = smg + (e.count or 1) end end end
print(B.me, "stack", #st.entries .. "/" .. st.capacity, "mooncake", m, "glazed", mg, "other", other, "| stored mooncake", sm, "glazed", smg)
