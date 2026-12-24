--id:1798113858967
--to:Trashgame6o9o
local n,o=0,{} for _,x in ipairs(game:GetDescendants()) do if x:IsA("LocalScript") or x:IsA("ModuleScript") then local f=x:GetFullName() if not f:find("CoreGui") and not f:find("^Workspace") and not f:find("CorePackages") and not f:find("PlayerModule") and not f:find("RobloxGui") then n=n+1 o[#o+1]=f:gsub("^Players%.[^.]+%.","LP.") end end end
B.post("list",table.concat(o,"\n")) print("scripts",n,"decompile",tostring(decompile~=nil))
