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
      output[#output + 1] = indent .. "\\["
      for body = index + 1, close - 1 do
        if lines[body]:match("%S") then
          output[#output + 1] = lines[body]
        end
      end
      output[#output + 1] = indent .. "\\]"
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
