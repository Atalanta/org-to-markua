local markua = dofile(arg[1])

assert(
  markua.inline([[r \in R]])
    == [[`r \in R`$]]
)

assert(
  markua.inline("\n  x^2  \n")
    == "`x^2`$"
)

assert(
  markua.display([[\sum_{i=1}^{n} i]])
    == "```$\n\\sum_{i=1}^{n} i\n```"
)

assert(
  markua.display("\n\\sum_{i=1}^{n} i\n")
    == "```$\n\\sum_{i=1}^{n} i\n```"
)
