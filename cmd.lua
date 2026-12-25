--id:1798230757838
--to:FlamedYou2,PINKYSAYSG
local T=getgenv().SAB_TEAM print(B.me,#T.log,"entries") for i=math.max(1,#T.log-28),#T.log do print("  ",tostring(T.log[i]):sub(1,190)) end
local o={} for k,v in pairs(T.hist or {}) do if type(v)~="table" then o[#o+1]=k.."="..tostring(v) end end print("hist",table.concat(o," "):sub(1,400))
