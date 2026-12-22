local directory = PANDOC_SCRIPT_FILE:match("^(.*)/") or "."
local blocks = dofile(directory .. "/mathematical-blocks.lua")

function Reader(sources, options)
  return pandoc.read(blocks.expand(tostring(sources)), "org", options)
end
