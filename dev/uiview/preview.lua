-- offline previewer: runs the farm in the mock with sample data and writes every page as a tree for preview.py
-- usage: SAB_SCRIPT=<file> texlua preview.lua OUTDIR pc|compact|large|phone [noteam]
local src = io.open("/tmp/uibuild/tests25.lua"):read("a")
src = src:gsub('local name = arg%[1%]', 'local name = "x"'):gsub('local DIR = [^\n]*', 'local DIR="/tmp/uibuild/"')
src = src:sub(1, src:find('\nlocal fn = S%[name%]'))
assert(load(src .. "\n" .. io.open("/tmp/uibuild/preview_body.lua"):read("a")))(arg[1], arg[2] or "pc", arg[3] ~= "noteam")
