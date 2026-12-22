local directory = PANDOC_SCRIPT_FILE:match("^(.*)/") or "."
local markua = dofile(directory .. "/mathematical-notation.lua")

local function is_display(inline)
  return inline.t == "Math" and inline.mathtype == "DisplayMath"
end

local function is_whitespace(inline)
  return inline.t == "Space"
      or inline.t == "SoftBreak"
      or inline.t == "LineBreak"
end

local function paragraph(inlines)
  while #inlines > 0 and is_whitespace(inlines[1]) do
    table.remove(inlines, 1)
  end
  while #inlines > 0 and is_whitespace(inlines[#inlines]) do
    table.remove(inlines)
  end
  if #inlines > 0 then
    return pandoc.Para(inlines)
  end
end

return {
  {
    Para = function(el)
      local blocks, current, split = {}, {}, false

      for _, inline in ipairs(el.content) do
        if is_display(inline) then
          split = true
          blocks[#blocks + 1] = paragraph(current)
          current = {}
          blocks[#blocks + 1] =
            pandoc.RawBlock("markdown", markua.display(inline.text))
        else
          current[#current + 1] = inline
        end
      end

      if split then
        blocks[#blocks + 1] = paragraph(current)
        return blocks
      end
    end,
  },
  {
    Math = function(el)
      return pandoc.RawInline("markdown", markua.inline(el.text))
    end,
  },
}
