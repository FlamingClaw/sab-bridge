--id:1796928078098
--to:o_oFlame3
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local C = SAB.CRATE or {}
local acts, files = {}, {}
for _, root in ipairs({ LP.PlayerScripts, LP.PlayerGui, game.ReplicatedStorage }) do
  for _, d in ipairs(root:GetDescendants()) do
    if (d:IsA("LocalScript") or d:IsA("ModuleScript")) then
      local ok, src = pcall(decompile, d)
      if ok and type(src) == "string" and src:find("CrateAction") then
        files[#files+1] = d.Name
        for a in src:gmatch('CrateAction:InvokeServer%(%s*"([%w_]+)"') do acts[a] = true end
        for a in src:gmatch('InvokeServer%(%s*"([%w_]+)"') do acts["?" .. a] = true end
        writefile("SAB/dec_crate_" .. d.Name .. ".txt", src)
      end
    end
  end
end
local al = {} for a in pairs(acts) do al[#al+1] = a end table.sort(al)
local cs = {} for k, v in pairs(C) do if type(v) ~= "function" and type(v) ~= "table" then cs[#cs+1] = k .. "=" .. tostring(v):sub(1, 30) end end
print(B.me, "files", table.concat(files, ","), "| acts", table.concat(al, ","), "| CRATE", table.concat(cs, " "))
