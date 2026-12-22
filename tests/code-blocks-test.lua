local code = dofile(arg[1])

local function expect(text, options, expected)
  local actual = code.render(text, options)
  assert(actual == expected,
    "expected:\n" .. expected .. "\nactual:\n" .. actual)
end

expect("plain\n", {},
  "{line-numbers: false}\n~~~\nplain\n~~~")

expect("plain", {},
  "{line-numbers: false}\n~~~\nplain\n~~~")

expect("a\n\nb\n", {},
  "{line-numbers: false}\n~~~\na\n\nb\n~~~")

expect("x = 1\n", { language = "python" },
  "{line-numbers: false}\n```python\nx = 1\n```")

expect("x\n", { numbered = true },
  "{line-numbers: true}\n~~~\nx\n~~~")

expect("x\n", { language = "python", numbered = true, start = "10" },
  "{line-numbers: true, number-from: 10}\n```python\nx\n```")

expect("x\n", { start = "10" },
  "{line-numbers: false}\n~~~\nx\n~~~")

expect("", {},
  "{line-numbers: false}\n~~~\n\n~~~")
