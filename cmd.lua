--id:1798407264997
--to:trashgame6o9
local HS=game:GetService("HttpService") local TS=game:GetService("TextService")
local paths={"rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"}
local g=Instance.new("ScreenGui") g.Name="IconProbe" g.Enabled=true g.DisplayOrder=-50 g.Parent=game.Players.LocalPlayer.PlayerGui
for _,p in ipairs(paths) do
 for _,w in ipairs({"Regular"}) do
  local names={"play-small","play-large","play-button","triangle-right","media-play","pause-small","stop-small","square","stop-large","trash-can","trash-bin","chain","link-chain","chevron-large-down","chevron-large-right","chevron-small-down","chevron-small-right","chevron-large-left","arrow-large-right","arrow-small-right","arrow-up-right","arrow-rotate-right","arrow-rotate-left","arrows-rotate","refresh","spinner","present","gift-box","gift-card","treasure-chest","basketball","ribbon","medal","podium","chart-bar","chart-bar-vertical","bar-chart","graph","speedometer","gauge","shield-check","shield-half","lock","lock-closed","eye","eye-slash","filter","funnel","sort","three-dots-horizontal","three-dots-vertical","three-bars-horizontal","menu","plus","circle-plus","circle-check","circle-x","circle-i","circle-question","triangle-exclamation","exclamation","info","lightbulb","lightning-bolt","flash","bolt-lightning","sun","moon","snowflake","cloud","rocket","rocket-launch","magic-wand","wand","sparkles","two-stacked-squares","copy","floppy-disk","save","hammer","hammer-code","tools","paintbrush","palette","three-people","group","person-plus","friends","hand","handshake","hand-wave","smile","robot","cat","dog","animal","bone","cheese","food","burger","fork-knife","cup","shopping-cart","shopping-basket","shopping-bag","store","dollar-sign","money","dollar","coins","currency","game-controller","computer","desktop","laptop","phone","screen","window","layout","grid-of-squares","squares-four","apps","tree-evergreen","campfire","flame","fire-flame","map","compass","pin","target","crosshair","key","door","exit","log-out","open-in-new"}
  local ok={} local bad={}
  for _,n in ipairs(names) do local t=Instance.new("TextLabel") t.Size=UDim2.fromOffset(200,40) t.Position=UDim2.fromOffset(-900,-900) t.TextSize=24 t.TextWrapped=false t.Text=n local s=pcall(function() t.FontFace=Font.new(p,Enum.FontWeight[w]) end) t.Parent=g task.wait() local b=t.TextBounds if s and b.X>0 and b.X<=34 then ok[#ok+1]=n else bad[#bad+1]=n..":"..math.floor(b.X) end t:Destroy() end
  print(B.me,w,"OK",table.concat(ok," ")) print("   not",table.concat(bad," "))
 end
end g:Destroy()
