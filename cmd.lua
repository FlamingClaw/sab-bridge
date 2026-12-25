--id:1798202947039
--to:Lightning_God121
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local list={}
for _,x in ipairs(RS.Modules:GetDescendants()) do if x:IsA("ModuleScript") then list[#list+1]=x end end
for _,x in ipairs(LP.PlayerScripts:GetDescendants()) do if (x:IsA("LocalScript") or x:IsA("ModuleScript")) then local f=x:GetFullName() if not f:find("PlayerModule") and not f:find("TopbarIcon") and not f:find("VirtualCursor") and not f:find("IntroCutscene") then list[#list+1]=x end end end
local buf,sz,part,fail,t0={},0,0,0,os.clock()
local function flush() if sz>0 then part=part+1 B.post("src"..part,table.concat(buf,"\n")) buf,sz={},0 end end
for i,x in ipairs(list) do
  local ok,s=pcall(decompile,x) if not ok or type(s)~="string" then fail=fail+1 s="-- FAIL "..tostring(s) end
  local f=x:GetFullName():gsub("^Players%.[^.]+%.",""):gsub("^ReplicatedStorage%.","")
  buf[#buf+1]="@@@FILE "..f.."\n"..s sz=sz+#s
  if sz>350000 then flush() end
  task.wait(0.05)
end
flush()
print("dumped",#list,"parts",part,"fail",fail,"sec",math.floor(os.clock()-t0))
