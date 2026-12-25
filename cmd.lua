--id:1798203977160
--to:PINKYSAYSG
if B.me~="PINKYSAYSG" then return end
local P=game:GetService("ReplicatedStorage").Packages
local out={} local list={P.ExpressivePrompts,P.Seam.Constructors.Memory.Scope,P.Seam.Modules.Trove,P.Seam}
for _,d in ipairs(P.ExpressivePrompts:GetDescendants()) do if d:IsA("LuaSourceContainer") then table.insert(list,2,d) end end
for _,d in ipairs(list) do local ok,s=pcall(decompile,d) out[#out+1]="\n=====FILE "..d:GetFullName().."\n"..tostring(s) task.wait(0.1) end
local t=table.concat(out) B.post("expr",t) print("files",#list,"bytes",#t)
