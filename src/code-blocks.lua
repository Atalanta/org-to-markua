local function render(text, options)
  local fence = "~~~"
  local label = ""
  if options.language then
    fence = "```"
    label = options.language
  end

  local attributes = "line-numbers: " .. tostring(options.numbered == true)
  if options.numbered and options.start then
    attributes = attributes .. ", number-from: " .. options.start
  end

  local body = text:gsub("\n$", "")

  return "{" .. attributes .. "}\n" .. fence .. label .. "\n" .. body .. "\n" .. fence
end

return {
  render = render,
}
