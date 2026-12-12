--id:1797103837987
--to:trashgame6o9
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService") local LP = game.Players.LocalPlayer
local function j(v) local ok, s = pcall(HS.JSONEncode, HS, v) return ok and s or tostring(v) end
for _, n in ipairs({"ChristmasPassAction","ElfJobsAction","WrappingAction","ChristmasAction","FairyAction"}) do
  local r = RS.Remotes:FindFirstChild(n)
  local ok, v = pcall(function() return r:InvokeServer("state") end)
  print("=== " .. n .. " " .. tostring(r and r.ClassName) .. " ok=" .. tostring(ok))
  local s = j(v) for i = 1, math.min(#s, 4000), 2000 do print(s:sub(i, i + 1999)) end
end
local a = {} for k, v in pairs(LP:GetAttributes()) do local l = k:lower() if l:find("christ") or l:find("elf") or l:find("ready") or l:find("pass") or l:find("snow") or l:find("candy") or l:find("wrap") or l:find("present") or l:find("fairy") or l:find("gift") then a[#a+1] = k .. "=" .. tostring(v) end end table.sort(a)
print("ATTRS", table.concat(a, ","))
