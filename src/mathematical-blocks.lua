local literal_blocks = { src = true, example = true, export = true, comment = true }

local function split_lines(source)
  local lines = {}
  for line in (source .. "\n"):gmatch("(.-)\n") do
    lines[#lines + 1] = line
  end
  return lines
end

local function find_end(lines, from)
  for index = from, #lines do
    if lines[index]:lower():match("^%s*#%+end_math%s*$") then
      return index
    end
  end
end

local function author_controls_breaks(parts)
  local body = table.concat(parts, "\n")
  return body:find("\\begin", 1, true)
    or body:find("\\end", 1, true)
    or body:find("\\\\", 1, true)
end

local function append_math(output, indent, parts)
  output[#output + 1] = indent .. "\\["
  if #parts > 1 and not author_controls_breaks(parts) then
    output[#output + 1] = indent .. "\\begin{gathered}"
    for index, part in ipairs(parts) do
      if index < #parts then
        output[#output + 1] = part .. " \\\\"
      else
        output[#output + 1] = part
      end
    end
    output[#output + 1] = indent .. "\\end{gathered}"
  else
    for _, part in ipairs(parts) do
      output[#output + 1] = part
    end
  end
  output[#output + 1] = indent .. "\\]"
end

local function expand(source)
  local lines = split_lines(source)
  local output = {}
  local literal = nil
  local index = 1

  while index <= #lines do
    local line = lines[index]
    local lower = line:lower()
    local began = lower:match("^%s*#%+begin_(%w+)")
    local ended = lower:match("^%s*#%+end_(%w+)")
    local close = nil

    if not literal and lower:match("^%s*#%+begin_math%s*$") then
      close = find_end(lines, index + 1)
    end

    if close then
      local indent = line:match("^%s*")
      local parts = {}
      for body = index + 1, close - 1 do
        if lines[body]:match("%S") then
          parts[#parts + 1] = lines[body]
        end
      end
      append_math(output, indent, parts)
      index = close
    else
      if literal then
        if ended == literal then
          literal = nil
        end
      elseif began and literal_blocks[began] then
        literal = began
      end
      output[#output + 1] = line
    end

    index = index + 1
  end

  return table.concat(output, "\n")
end

return {
  expand = expand,
}
