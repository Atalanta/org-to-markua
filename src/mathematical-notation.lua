local function trim(text)
  return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

return {
  inline = function(text)
    return "`" .. trim(text) .. "`$"
  end,

  display = function(text)
    return "```$\n" .. trim(text) .. "\n```"
  end,
}
