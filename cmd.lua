--id:1794966415727
local B = ...
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local now = workspace:GetServerTimeNow()
local function parse(s)
  if type(s) ~= "string" or s:find("-") then return nil end
  local p = {}
  for n in s:gmatch("%d+") do p[#p+1] = tonumber(n) end
  if #p == 2 then return p[1]*60+p[2] elseif #p == 3 then return p[1]*3600+p[2]*60+p[3] end
end
for _, s in ipairs(plot.WaxStations:GetChildren()) do
  if s:GetAttribute("HasSquishy") then
    local ph = s:FindFirstChild("SquishyPlaceHolder")
    local tg = ph and ph:FindFirstChild("TimerGui")
    local tl = tg and tg:FindFirstChildWhichIsA("TextLabel", true)
    local e = s:GetAttribute("PourEnd")
    local lab = tl and parse(tl.Text)
    print(("st %-3s label %-9s =%6s  PourEnd-now %6s  gap %5s  helps %s full %s long %s tgOn %s"):format(s.Name, tl and tl.Text or "?", tostring(lab),
      e and math.floor(e-now) or "-", (lab and e) and math.floor(lab-(e-now)) or "-", tostring(s:GetAttribute("Helpers")), tostring(s:GetAttribute("PourFull")), tostring(s:GetAttribute("PourLong")), tostring(tg and tg.Enabled)))
  end
end
print("Teams", getgenv().SAB.CFG.Teams, "Lite", getgenv().SAB.CFG.Lite)
local tags = game:GetService("CollectionService"):GetTags(plot.WaxStations["1"])
print("tags st1", table.concat(tags, ","))
