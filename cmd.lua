--id:1796900818233
--to:o_oFlame3,FlamedYou2
local T = getgenv().SAB_TEAM
pcall(T.paint)
local out = {}
for _, k in ipairs({ "mode", "stats", "derby", "guild", "extra" }) do local l = T.ui[k] out[#out+1] = l and l.Text or "-" end
for i, l in ipairs(T.ui.passRows) do if l.Parent.Visible then out[#out+1] = l.Text end end
local rows = {} for i, r in ipairs(T.ui.rows) do if r.l.Parent.Visible then rows[#rows+1] = r.l.Text end end
print(B.me, table.concat(out, " || "), " ## ", table.concat(rows, " ## "))
