--id:1796944286610
--to:o_oFlame3
local out = {}
for _, f in ipairs(listfiles("SAB")) do
  if f:find("dec_ch_") then
    local s = readfile(f)
    local hits = {}
    for a in s:gmatch('InvokeServer%(%s*[^,]-,?%s*"([%w_]+)"') do hits[a] = true end
    for a in s:gmatch('act%(%s*"([%w_]+)"') do hits[a] = true end
    for a in s:gmatch('request%(%s*"([%w_]+)"') do hits[a] = true end
    for a in s:gmatch('Request%(%s*"([%w_]+)"') do hits[a] = true end
    local h = {} for a in pairs(hits) do h[#h+1] = a end
    local flag = (s:lower():find("donat") and "D" or "") .. (s:lower():find("bank") and "B" or "")
    out[#out+1] = f:match("dec_ch_(.-)%.txt") .. "(" .. #s .. flag .. "):" .. table.concat(h, ",")
  end
end
print(B.me, table.concat(out, " | "))
