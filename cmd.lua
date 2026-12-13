--id:1797150900223
--to:autofarmcash0,o_oFlame3
local a = pcall(function() return settings().Rendering.QualityLevel end) and tostring(settings().Rendering.QualityLevel) or "?"
local ugs = UserSettings():GetService("UserGameSettings")
print(B.me, "render", a, "saved", tostring(ugs.SavedQualityLevel), "meshLOD", pcall(function() return settings().Rendering.MeshPartDetailLevel end) and tostring(settings().Rendering.MeshPartDetailLevel) or "?")
