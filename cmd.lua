--id:1798407239591
--to:trashgame6o9
local HS=game:GetService("HttpService") local TS=game:GetService("TextService")
local paths={"rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"}
local g=Instance.new("ScreenGui") g.Name="IconProbe" g.Enabled=true g.DisplayOrder=-50 g.Parent=game.Players.LocalPlayer.PlayerGui
for _,p in ipairs(paths) do
 for _,w in ipairs({"Regular","Bold"}) do
  local names={"house","house-tree","gear","people","person","two-people","paw","box","fire","trophy","chart-line","magnifying-glass","play","pause","stop","x","minus","check","link","crown","star","coin","robux","cart","circle","bolt","lightning","butter","list","grid","shield","server","chevron-down","chevron-right","arrow-right","bell","clock","sliders","package","flag","power","wrench","pencil","trash","folder","tree","gift","heart","controller","monitor","speaker-wave","calendar","globe","tag","flask","leaf"}
  local ok={} local bad={}
  for _,n in ipairs(names) do local t=Instance.new("TextLabel") t.Size=UDim2.fromOffset(200,40) t.Position=UDim2.fromOffset(-900,-900) t.TextSize=24 t.TextWrapped=false t.Text=n local s=pcall(function() t.FontFace=Font.new(p,Enum.FontWeight[w]) end) t.Parent=g task.wait() local b=t.TextBounds if s and b.X>0 and b.X<=34 then ok[#ok+1]=n else bad[#bad+1]=n..":"..math.floor(b.X) end t:Destroy() end
  print(B.me,w,"OK",table.concat(ok," ")) print("   not",table.concat(bad," "))
 end
end g:Destroy()
