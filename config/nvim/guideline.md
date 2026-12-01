# LaTeX math snippets: cheat sheet

Works in `.tex` files only. Snippets come from two places:
- the plugin `luasnip-latex-snippets.nvim` (Gilles Castel's style)
- your own `lua/config/snippets/tex.lua` (Greek, bold, matrices, operators, fixes)

Every trigger below was tested by typing it in Neovim.

## How it works

- Snippets expand **by themselves** as you type. No Tab needed.
- They only fire **inside math** (`\( \)`, `\[ \]`, `$ $`, `align*`, …). In normal text `;a` stays `;a`.
- `|` below marks where the cursor lands.
- **Tab** jumps to the next box. After the last box, Tab jumps out of the snippet.
- Inside math there's no completion popup, so Tab always jumps. Press `Ctrl-Space` if you want the popup.
- **Wrap text you already wrote:** select it in visual mode, press Tab, then type `sq`, `mk`, `lr(` or `dint`. The selected text goes inside.
- Typing a `\command` yourself never triggers anything, so `\max` and `\mathbf` stay as you typed them.

## Preamble

```latex
\usepackage{amsmath, amssymb, mathtools} % \mathbb, \boxed, \operatorname, \coloneqq
\usepackage{siunitx}                     % only if you use SI
```

## Start math (in normal text)

| Type | Get |
|---|---|
| `mk` | `\( \| \)` inline math |
| `dm` | `\[ \| \]` display math (on its own lines) |
| `ali` (start of line) | `\begin{align*}` … `\end{align*}` |
| `beg` (start of line) | `\begin{\|}` … `\end{}`. The name is typed once and copied to `\end` |
| `case` (in math) | `\begin{cases}` … `\end{cases}` |

## Fractions, powers, subscripts

| Type | Get |
|---|---|
| `//` | `\frac{\|}{}` |
| `ab/` | `\frac{ab}{\|}` |
| `(a+b)/` | `\frac{a+b}{\|}` |
| `x1` | `x_{1}` (any letter followed by a digit) |
| `xnn` `xii` `xp1` | `x_{n}` `x_{i}` `x_{n+1}` |
| `__` | `_{\|}` |
| `sr` / `cb` | `^2` / `^3` |
| `td` | `^{\|}` |
| `invs` | `^{-1}` |
| `compl` | `^{c}` |
| `sq` | `\sqrt{\|}` |

## Greek: `;` + letter

| | | | | | |
|---|---|---|---|---|---|
| `;a` α | `;b` β | `;g` γ | `;G` Γ | `;d` δ | `;D` Δ |
| `;e` ε | `;ve` varε | `;z` ζ | `;h` η | `;t` θ | `;T` Θ |
| `;k` κ | `;l` λ | `;L` Λ | `;m` μ | `;n` ν | `;x` ξ |
| `;X` Ξ | `;p` π | `;P` Π | `;r` ρ | `;s` σ | `;S` Σ |
| `;f` φ | `;vf` varφ | `;F` Φ | `;c` χ | `;y` ψ | `;Y` Ψ |
| `;o` ω | `;O` Ω | | | | |

Full names also work: `alpha` → `\alpha`, `tau` → `\tau`, and so on. `2;o` → `2\omega`.

## Functions and operators

| Type | Get |
|---|---|
| `sin` `cos` `tan` `arcsin` `ln` `log` `exp` | `\sin` … (backslash added for you) |
| `log__2` | `\log _{2}` |
| `det` `dim` `ker` `max` `min` `sup` `arg` `gcd` | `\det` … |
| `opn` | `\operatorname{\|}` (any operator name, e.g. `proj`, `span`, `rank`) |

## Calculus

| Type | Get |
|---|---|
| `sum` | `\sum_{n=1}^{\infty} a_n z^n`. Type over each part, Tab to the next |
| `lim` | `\lim_{n \to \infty}` |
| `prod` | `\prod_{n=1}^{\infty}` |
| `int` / `oint` | `\int` / `\oint` |
| `dint` | `\int_{-\infty}^{\infty}` |
| `part` | `\frac{\partial V}{\partial x}` |
| `ddx` | `\frac{\mathrm{dV}}{\mathrm{dx}}` |
| `ooo` or `inf` | `\infty` |
| `nabl` | `\nabla` |

## Relations, arrows, operators

| Type | Get | Type | Get |
|---|---|---|---|
| `<=` | `\le` | `**` | `\cdot` |
| `>=` | `\ge` | `xx` | `\times` |
| `!=` | `\neq` | `+-` | `\pm` |
| `~=` | `\approx` | `-+` | `\mp` |
| `~~` | `\sim` | `...` | `\ldots` |
| `->` | `\to` | `-->` | `\longrightarrow` |
| `=>` | `\implies` | `<->` | `\leftrightarrow` |
| `iff` | `\iff` | `!>` | `\mapsto` |
| `<<` | `\ll` | `>>` | `\gg` |
| `:=` | `\coloneqq` (needs mathtools) | | |

## Brackets

| Type | Get |
|---|---|
| `lr(` `lr[` `lr{` `lr\|` | `\left( \| \right)` and the same for the others |
| `lra` | `\left< \| \right>` |
| `abs` | `\left\| \| \right\|` |
| `norm` | `\\|\|\\|` |
| `floor` / `ceil` | `\left\lfloor \| \right\rfloor` / the same with `\lceil` |

## Fonts and accents

| Type | Get |
|---|---|
| `bf` | `\mathbf{\|}` |
| `abf` | `\mathbf{a}` (works with any letter: bold vectors) |
| `vec` / `u,.` | `\vec{\|}` / `\vec{u}` |
| `Ahat` | `\hat{A}` |
| `Abar` / `EAbar` | `\overline{A}` / `\overline{EA}` (logic NOT) |
| `rm` | `\mathrm{\|}` |
| `tt` / `stt` | `\text{\|}` / `_\text{\|}` |
| `box` | `\boxed{\|}` |
| `mcal` | `\mathcal{\|}` |
| `RR` `QQ` `ZZ` `NN` | `\mathbb{R}` … |

## Matrices and vectors

| Type | Get |
|---|---|
| `22bm` | 2×2 `bmatrix` with square brackets. Tab moves cell by cell |
| `23pm` | 2×3 `pmatrix` with round brackets |
| `33vm` | 3×3 `vmatrix` with bars (a determinant) |
| `bmat` / `pmat` | empty one-line bmatrix / pmatrix |
| `cvec` | `\begin{pmatrix} x_1 \\ \vdots \\ x_n \end{pmatrix}` (type `x` once and it's copied to both places) |
| `c..` `v..` `d..` | `\cdots` `\vdots` `\ddots` |

For sized matrices, type rows then columns, then `b`, `p` or `v`, then `m`. Rows and columns go up to 9.

## Sets and logic

| Type | Get | Type | Get |
|---|---|---|---|
| `inn` | `\in` | `EE` | `\exists` |
| `notin` | `\not\in` | `AA` | `\forall` |
| `cc` | `\subset` | `OO` | `\emptyset` |
| `UU` | `\cup` | `\|\|` | `\mid` |
| `Nn` | `\cap` | `xor` | `\oplus` |

## Electrical engineering extras

- `10ang 30deg` → `10\angle 30^{\circ}` (phasor)
- `A xor B` → `A \oplus B`
- `EAbar` → `\overline{EA}`

## Worked example

Goal: $\boxed{\operatorname{proj}_{\mathbf{a}} \mathbf{b} = \frac{\mathbf{b}\cdot\mathbf{a}}{\|\mathbf{a}\|^2}\mathbf{a}}$

| Step | Type | Now you have |
|---|---|---|
| 1 | `dm` | `\[ \| \]` |
| 2 | `box` | `\boxed{\|}` |
| 3 | `opn` `proj` Tab `__` `abf` Tab | `\operatorname{proj}_{\mathbf{a}}\|` |
| 4 | ` bbf = ` | `… \mathbf{b} = \|` |
| 5 | `//` `bbf**abf` Tab | `\frac{\mathbf{b}\cdot \mathbf{a}}{\|}` |
| 6 | `norm` `abf` Tab `sr` Tab | `…{\\|\mathbf{a}\\|^2}\|` |
| 7 | `abf` Tab | done, with the cursor after `\boxed{…}` |

## VimTeX: grab and edit blocks (normal mode)

Text objects work after an operator: `v` select, `d` delete, `c` change, `y` copy.
`i` = inside only, `a` = including the surrounding part.

| Keys | Grabs |
|---|---|
| `i$` / `a$` | math block: inside / including `$ $` or `\[ \]` |
| `ie` / `ae` | `\begin{…}`…`\end{…}`: inside / including the begin/end lines |
| `id` / `ad` | brackets `( )` `[ ]` `\left( \right)`: inside / including them |
| `im` / `am` | one `\item` |
| `iP` / `aP` | a whole section |

Examples: `vi$` select inside math, `cie` rewrite an environment's contents, `da$` delete a math block with its `$`.

| Keys | Does |
|---|---|
| `cse` / `dse` | change / delete the surrounding environment name |
| `tse` | toggle star: `align` ↔ `align*` |
| `cs$` / `ds$` | change / delete the surrounding math |
| `ts$` | inline `$…$` ↔ display `\[…\]` |
| `csd` / `dsd` | change / delete the surrounding brackets |
| `tsd` | `( )` ↔ `\left( \right)` |
| `csc` / `dsc` | change / delete the surrounding `\command{}` |
| `tsf` | `\frac{a}{b}` ↔ `a/b` |
| `%` | jump to the matching bracket or begin/end |

`ic` / `ac` (inside a `\command{}`) don't work in `.tex` files: treesitter-textobjects (`lua/config/plugins/textobjects.lua`) already uses those keys for "class".

## Gotchas

- A letter followed by a digit always becomes a subscript: `x1` → `x_{1}`.
- Short words fire inside longer ones: `maxim` → `\max im`.
- `lim` fires before you can finish `limsup`, and `sin` before `sinh`. Type `\limsup` and `\sinh` yourself.
- `bmat22` gives an empty matrix with `22` inside it. For a sized matrix, use `22bm`.
- To type a literal `;a` in math, put a space between them: `; a`.
- If something expands by mistake, press Backspace, or Esc then `u` to undo.

## Add your own

Open `lua/config/snippets/tex.lua` and add one line, for example:

```lua
add("hbar", t("\\hbar"))                          -- plain text
add("eval", { t("\\Big|_{"), i(1), t("}") })      -- with a Tab box
```

Then restart Neovim.
