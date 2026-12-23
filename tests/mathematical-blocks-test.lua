local blocks = dofile(arg[1])

local function expect(source, expected)
  local actual = blocks.expand(source)
  assert(actual == expected,
    "expected:\n" .. expected .. "\nactual:\n" .. actual)
end

expect(
  "#+begin_math\na \\in A\n#+end_math\n",
  "\\[\na \\in A\n\\]\n"
)

expect(
  "#+BEGIN_MATH\na \\in A\n#+END_MATH\n",
  "\\[\na \\in A\n\\]\n"
)

expect(
  "#+begin_math\n\\sum_{i=1}^{n} a_i\n\\leq x*y*z\n#+end_math",
  "\\[\n\\begin{gathered}\n\\sum_{i=1}^{n} a_i \\\\\n\\leq x*y*z\n\\end{gathered}\n\\]"
)

expect(
  "#+begin_math\na\n\nb\n#+end_math\n",
  "\\[\n\\begin{gathered}\na \\\\\nb\n\\end{gathered}\n\\]\n"
)

expect(
  "#+begin_math\n|S| = 4\n\nS = \\{a, b\\}\n\n|I| = 2\n#+end_math\n",
  "\\[\n\\begin{gathered}\n|S| = 4 \\\\\nS = \\{a, b\\} \\\\\n|I| = 2\n\\end{gathered}\n\\]\n"
)

expect(
  "#+begin_math\na \\\\\nb\n#+end_math\n",
  "\\[\na \\\\\nb\n\\]\n"
)

expect(
  "#+begin_math\n\\begin{aligned}\na &= b \\\\\nc &= d\n\\end{aligned}\n#+end_math\n",
  "\\[\n\\begin{aligned}\na &= b \\\\\nc &= d\n\\end{aligned}\n\\]\n"
)

expect(
  "- item\n  #+begin_math\n  a\n  b\n  #+end_math\n",
  "- item\n  \\[\n  \\begin{gathered}\n  a \\\\\n  b\n  \\end{gathered}\n  \\]\n"
)

expect(
  "- item\n  #+begin_math\n  a \\in A\n  #+end_math\n",
  "- item\n  \\[\n  a \\in A\n  \\]\n"
)

expect(
  "#+begin_math\na\n#+end_math\ntext\n#+begin_math\nb\n#+end_math\n",
  "\\[\na\n\\]\ntext\n\\[\nb\n\\]\n"
)

local literal = {
  "#+begin_example\n#+begin_math\na\n#+end_math\n#+end_example\n",
  "#+begin_src org\n#+begin_math\na\n#+end_math\n#+end_src\n",
  "#+BEGIN_EXPORT latex\n#+begin_math\na\n#+end_math\n#+END_EXPORT\n",
  "#+begin_comment\n#+begin_math\na\n#+end_math\n#+end_comment\n",
}
for _, source in ipairs(literal) do
  expect(source, source)
end

expect(
  "#+begin_example\nx\n#+end_example\n#+begin_math\na\n#+end_math\n",
  "#+begin_example\nx\n#+end_example\n\\[\na\n\\]\n"
)

expect(
  "#+begin_math\na \\in A\nno end here\n",
  "#+begin_math\na \\in A\nno end here\n"
)

expect("plain text\n", "plain text\n")
expect("", "")
