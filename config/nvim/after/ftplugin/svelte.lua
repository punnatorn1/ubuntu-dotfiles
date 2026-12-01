local set = vim.opt_local
set.tabstop = 4
set.shiftwidth = 4
set.softtabstop = -1
set.expandtab = false

function _G.SvelteIndent()
  local indenter = require("nvim-treesitter.indent")
  local indent = require("nvim-treesitter").indentexpr()
  if indent < 0 then return indent end
  local row = vim.v.lnum - 1
  local node = vim.treesitter.get_node({ pos = { row, 0 }, ignore_injections = true })
  local parent = node and node:parent()
  if not (node and node:type() == "raw_text" and parent
    and (parent:type() == "script_element" or parent:type() == "style_element")) then
    return indent
  end
  -- shortcut: normalize embedded block padding until Tree-sitter matches Svelte's formatter.
  local base, size = 0, math.huge
  vim.treesitter.get_parser():for_each_tree(function(tree, language)
    local root = tree:root()
    if not indenter.comment_parsers[language:lang()]
      and vim.treesitter.is_in_node_range(root, row, 0) and root:byte_length() < size then
      size = root:byte_length()
      local start_row, _, offset = root:start()
      base = offset ~= 0 and vim.fn.indent(start_row + 1) or 0
    end
  end)
  return indent - base + vim.fn.indent(parent:start() + 1) + vim.fn.shiftwidth()
end
set.indentexpr = "v:lua.SvelteIndent()"

vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "")
  .. "|setlocal tabstop< shiftwidth< softtabstop< expandtab< indentexpr<"
