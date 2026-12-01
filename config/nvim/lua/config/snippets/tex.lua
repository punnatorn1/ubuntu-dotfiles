-- Extra LaTeX math snippets on top of luasnip-latex-snippets (plugins/latex_snip.lua).
-- Cheat sheet: ~/.config/nvim/guideline.md
local ls = require("luasnip")
local s = ls.snippet
local sn = ls.snippet_node
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local d = ls.dynamic_node
local rep = require("luasnip.extras").rep

-- only inside math, and not while typing a \command by hand
local function math(line_to_cursor)
  return vim.fn["vimtex#syntax#in_mathzone"]() == 1 and not line_to_cursor:find("\\%a+$")
end

-- all are autosnippets; default priority (1000) beats the plugin's (0), so same-name triggers here win
local auto = {}
local function add(trig, nodes, opts)
  table.insert(auto, s(vim.tbl_extend("force", { trig = trig, condition = math }, opts or {}), nodes))
end

-- Greek: ;a -> \alpha (full names like `alpha` also work, from the plugin)
local greek = {
  a = "alpha", b = "beta", g = "gamma", G = "Gamma", d = "delta", D = "Delta",
  e = "epsilon", ve = "varepsilon", z = "zeta", h = "eta", t = "theta", T = "Theta",
  k = "kappa", l = "lambda", L = "Lambda", m = "mu", n = "nu", x = "xi", X = "Xi",
  p = "pi", P = "Pi", r = "rho", s = "sigma", S = "Sigma", f = "phi", vf = "varphi",
  F = "Phi", c = "chi", y = "psi", Y = "Psi", o = "omega", O = "Omega",
}
for key, name in pairs(greek) do
  add(";" .. key, t("\\" .. name), { wordTrig = false })
end

-- fonts: `bf` -> \mathbf{|}, `abf` -> \mathbf{a}
add("bf", { t("\\mathbf{"), i(1), t("}") })
add("(%a)bf", f(function(_, snip) return "\\mathbf{" .. snip.captures[1] .. "}" end),
  { trigEngine = "pattern", wordTrig = false })
add("vec", { t("\\vec{"), i(1), t("}") })
add("rm", { t("\\mathrm{"), i(1), t("}") })
add("box", { t("\\boxed{"), i(1), t("}") })

-- operators
add("opn", { t("\\operatorname{"), i(1), t("}") })
for _, w in ipairs({ "det", "dim", "ker", "max", "min", "sup", "arg", "gcd", "oint" }) do
  add(w, t("\\" .. w .. " "))
end

-- symbols
add("+-", t("\\pm "), { wordTrig = false })
add("-+", t("\\mp "), { wordTrig = false })
add("~=", t("\\approx "), { wordTrig = false })
add("c..", t("\\cdots "))
add("v..", t("\\vdots "))
add("d..", t("\\ddots "))
add("xor", t("\\oplus"))
add("ang", t("\\angle "), { wordTrig = false })
add("deg", t("^{\\circ}"), { wordTrig = false })

-- fixes for plugin snippets that don't compile with amsmath/amssymb, or are broken
add("abs", { t("\\left| "), i(1), t(" \\right|") })
add("OO", t("\\emptyset"), { wordTrig = false })
add("cvec", { t("\\begin{pmatrix} "), i(1, "x"), t("_1 \\\\ \\vdots \\\\ "), rep(1), t("_"), i(2, "n"), t(" \\end{pmatrix}") })

-- matrices: 22bm -> 2x2 bmatrix, 23pm -> pmatrix, 33vm -> vmatrix (determinant).
-- size goes first because the plugin turns letter+digit (m2) into a subscript (m_{2})
add("(%d)(%d)([bpv])m", d(1, function(_, snip)
  local env = snip.captures[3] .. "matrix"
  local rows, cols = tonumber(snip.captures[1]), tonumber(snip.captures[2])
  local nodes = { t({ "\\begin{" .. env .. "}", "" }) }
  for r = 1, rows do
    table.insert(nodes, t("\t"))
    for c = 1, cols do
      table.insert(nodes, i((r - 1) * cols + c))
      if c < cols then table.insert(nodes, t(" & ")) end
    end
    table.insert(nodes, t(r < rows and { " \\\\", "" } or { "", "" }))
  end
  table.insert(nodes, t("\\end{" .. env .. "}"))
  return sn(nil, nodes)
end), { trigEngine = "pattern" })

ls.add_snippets("tex", auto, { type = "autosnippets" })
