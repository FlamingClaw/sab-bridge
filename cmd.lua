--id:1798204241325
--to:PINKYSAYSG
if B.me~="PINKYSAYSG" then return end
local P=game:GetService("ReplicatedStorage").Packages.Seam
local list={P.Modules.StateManager,P.Modules.UpdateSignals,P.Modules.Batch,P.Modules.Signal,P.Modules.Signal.Connection,P.Constructors.States.Computed,P.Constructors.States.Value,P.Constructors.States.Animation.Spring,P.Constructors.States.Animation.Tween,P.Constructors.States.Rendered,P.Constructors.Declarations.New,P.Constructors.Connections.OnEvent,P.Constructors.Declarations.FollowProperty}
local out={} for _,d in ipairs(list) do local ok,s=pcall(decompile,d) out[#out+1]="\n=====FILE "..d:GetFullName().."\n"..tostring(s) task.wait(0.1) end
local t=table.concat(out) B.post("seam",t) print("bytes",#t)
