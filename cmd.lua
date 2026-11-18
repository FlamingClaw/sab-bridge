--id:1794966471450
local B = ...
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local function parse(s)
  if type(s) ~= "string" or s:find("-") then return nil end
  local p = {}
  for n in s:gmatch("%d+") do p[#p+1] = tonumber(n) end
  if #p == 2 then return p[1]*60+p[2] elseif #p == 3 then return p[1]*3600+p[2]*60+p[3] end
end
local function snap()
  local r = {}
  for _, s in ipairs(plot.WaxStations:GetChildren()) do
    if s:GetAttribute("HasSquishy") then
      local tl = s.SquishyPlaceHolder.TimerGui:FindFirstChildWhichIsA("TextLabel", true)
      r[s.Name] = { lab = parse(tl.Text), pe = s:GetAttribute("PourEnd") }
    end
  end
  return r
end
local function pa()
  local a = {}
  for _, k in ipairs({"PetWaxSpeed","PetLongWax","PetSocialWax","GuildPerkWax","GuildUpWax","WaxBoostEnds","FastWax","SuperFastWax","PetWaxStirPerMinute","PetWaxStir"}) do a[#a+1] = k .. "=" .. tostring(LP:GetAttribute(k)) end
  return table.concat(a, " ")
end
print("team now:", SAB.TM.current(), "|", pa())
local t0 = workspace:GetServerTimeNow()
local a = snap()
task.wait(6)
local t1 = workspace:GetServerTimeNow()
local b = snap()
print(("6s on same team: dt=%.1f"):format(t1 - t0))
for k, v in pairs(b) do if a[k] and a[k].lab and v.lab then print("  st", k, "label drop", a[k].lab - v.lab, "PourEnd moved", (v.pe or 0) - (a[k].pe or 0)) end end
print("equip wax:", SAB.TM.equip("wax"))
task.wait(3)
print("team now:", SAB.TM.current(), "|", pa())
local c = snap() local t2 = workspace:GetServerTimeNow()
task.wait(8)
local d = snap() local t3 = workspace:GetServerTimeNow()
print(("switch window dt=%.1f, then 8s on wax dt=%.1f"):format(t2 - t1, t3 - t2))
for k, v in pairs(d) do if b[k] and b[k].lab and c[k].lab and v.lab then
  print("  st", k, "label b->c", b[k].lab - c[k].lab, " c->d", c[k].lab - v.lab, " PourEnd moved", (v.pe or 0) - (b[k].pe or 0), " label now", v.lab) end end
print("equip glaze back:", SAB.TM.equip("glaze"))
task.wait(3)
local e = snap()
for k, v in pairs(e) do if d[k] and d[k].lab and v.lab then print("  st", k, "label after back", d[k].lab - v.lab) end end
print("team now:", SAB.TM.current(), "|", pa())
