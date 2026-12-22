local directory = PANDOC_SCRIPT_FILE:match("^(.*)/") or "."
local markua = dofile(directory .. "/mathematical-notation.lua")

return {
  {
    Para = function(el)
      if #el.content == 1
          and el.content[1].t == "Math"
          and el.content[1].mathtype == "DisplayMath" then
        return pandoc.RawBlock("markdown", markua.display(el.content[1].text))
      end
    end,
  },
  {
    Math = function(el)
      return pandoc.RawInline("markdown", markua.inline(el.text))
    end,
  },
}
