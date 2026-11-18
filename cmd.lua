--id:1794962750603
local B = ...
local RunS = game:GetService("RunService")
for _, sigName in ipairs({"RenderStepped", "Heartbeat", "Stepped", "PreRender", "PostSimulation", "PreSimulation", "PreAnimation"}) do
  local ok, sig = pcall(function() return RunS[sigName] end)
  if ok and sig then
    local cs = getconnections(sig)
    local bySrc = {}
    for _, c in ipairs(cs) do
      local src = "?"
      local f = c.Function
      if f then
        local okI, info = pcall(debug.getinfo, f)
        if okI and info then src = tostring(info.source or info.short_src):gsub("^=", ""):sub(-60) .. ":" .. tostring(info.linedefined or info.currentline) end
      end
      bySrc[#bySrc + 1] = src
    end
    print(sigName, #cs)
    for _, s in ipairs(bySrc) do print("   ", s) end
  end
end
