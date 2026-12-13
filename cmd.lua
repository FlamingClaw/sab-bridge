--id:1797126185098
--to:PINKYSAYSG,o_oFlame3
local c = { Decal = 0, Texture = 0, SurfaceAppearance = 0, MeshTex = 0, ParticleOn = 0, BeamOn = 0, TrailOn = 0, SoundPlaying = 0, Sound = 0, LightOn = 0, BillboardOn = 0, SurfaceGuiOn = 0 }
for _, d in ipairs(game:GetDescendants()) do
  local ok = pcall(function()
    if d:IsA("Decal") then if d:IsA("Texture") then c.Texture = c.Texture + 1 else c.Decal = c.Decal + 1 end
    elseif d:IsA("SurfaceAppearance") then c.SurfaceAppearance = c.SurfaceAppearance + 1
    elseif d:IsA("MeshPart") and d.TextureID ~= "" then c.MeshTex = c.MeshTex + 1
    elseif d:IsA("ParticleEmitter") and d.Enabled then c.ParticleOn = c.ParticleOn + 1
    elseif d:IsA("Beam") and d.Enabled then c.BeamOn = c.BeamOn + 1
    elseif d:IsA("Trail") and d.Enabled then c.TrailOn = c.TrailOn + 1
    elseif d:IsA("Sound") then c.Sound = c.Sound + 1 if d.IsPlaying and d.Volume > 0 then c.SoundPlaying = c.SoundPlaying + 1 end
    elseif d:IsA("Light") and d.Enabled then c.LightOn = c.LightOn + 1
    elseif d:IsA("BillboardGui") and d.Enabled then c.BillboardOn = c.BillboardOn + 1
    elseif d:IsA("SurfaceGui") and d.Enabled then c.SurfaceGuiOn = c.SurfaceGuiOn + 1 end
  end)
end
local o = {} for k, v in pairs(c) do o[#o+1] = k .. "=" .. v end table.sort(o)
local SAB = getgenv().SAB
print(B.me, table.concat(o, ","), "| HideHud", tostring(SAB.CFG.HideHud), "3D", tostring(SAB.CFG.NoRender), "vol", tostring(UserSettings and pcall(function() return UserSettings():GetService("UserGameSettings").MasterVolume end)))
