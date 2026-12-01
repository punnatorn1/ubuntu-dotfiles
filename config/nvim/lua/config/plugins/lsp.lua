return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      'saghen/blink.cmp',
      {
        "folke/lazydev.nvim",
        ft = "lua", -- only load on lua files
        opts = {
          library = {
            -- Load luvit types when the `vim.uv` word is found
            { path = "${3rd}/luv/library", words = { "vim%.uv" } },
          },
          servers = {
            marksman = {}
          }
        },
      },
    },
    config = function()
      local capabilities = {
        textDocument = {
          foldingRange = {
            dynamicRegistration = false,
            lineFoldingOnly = true
          }
        }
      }

      -------------------------------------------------------------------------------------------------

      capabilities = require('blink.cmp').get_lsp_capabilities(capabilities)

      vim.lsp.config.clangd = {
        capabilities = capabilities,
        cmd = {
          "clangd",
          "--offset-encoding=utf-16",
        },
        filetypes = { "c", "cpp", "objc", "objcpp", "cuda", "arduino" },
      }
      vim.lsp.enable("clangd")

      vim.lsp.config("ts_ls", {
        capabilities = capabilities,
      })

      vim.lsp.config("svelte", {
        capabilities = capabilities,
      })

      vim.lsp.enable({
        "ts_ls",
        "svelte",
      })

      vim.lsp.config.lua_ls = {
        capabilities = capabilities,
      }
      vim.lsp.enable("lua_ls")

      vim.lsp.config.pyright = {
        capabilities = capabilities,
        -- Use the project's uv .venv; notebooks' LSP copy lives in /tmp, so fall back to nvim's cwd
        before_init = function(_, config)
          local venv_python = (config.root_dir or vim.fn.getcwd()) .. "/.venv/bin/python"
          if vim.fn.executable(venv_python) == 1 then
            config.settings.python.pythonPath = venv_python
          end
          -- Notebooks: ipynb.nvim's LSP copy lives in /tmp (no project root), and a bare last-line expression is how a cell shows output
          if not config.root_dir then
            config.settings.python.analysis.diagnosticSeverityOverrides = { reportUnusedExpression = "none" }
            -- the /tmp copy has no project folder, so project imports (`from app.config import ...`) need cwd on the search path
            config.settings.python.analysis.extraPaths = { vim.fn.getcwd() }
          end
        end,
      }
      vim.lsp.enable("pyright")

      vim.lsp.enable("ruff")

      vim.lsp.config.marksman = {
        capabilities = capabilities,
      }
      vim.lsp.enable("marksman")

      local closing_labels_ns = vim.api.nvim_create_namespace("dart_closing_labels")
      vim.api.nvim_create_autocmd("LspDetach", {
        group = vim.api.nvim_create_augroup("my.lsp.dart_closing_labels", { clear = true }),
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if client and client.name == "dartls" then
            vim.api.nvim_buf_clear_namespace(ev.buf, closing_labels_ns, 0, -1)
          end
        end,
      })

      -- Blink 1.x cannot merge the completion data advertised by Neovim 0.13.
      vim.lsp.config("dartls", {
        handlers = {
          ["dart/textDocument/publishClosingLabels"] = function(err, result)
            if err or not result then return end
            local bufnr = vim.fn.bufnr(vim.uri_to_fname(result.uri))
            if not vim.api.nvim_buf_is_loaded(bufnr) then return end
            vim.api.nvim_buf_clear_namespace(bufnr, closing_labels_ns, 0, -1)
            local labels_by_line = {}
            local line_count = vim.api.nvim_buf_line_count(bufnr)
            for _, label in ipairs(result.labels) do
              local row = label.range["end"].line
              if row >= 0 and row < line_count then
                labels_by_line[row] = labels_by_line[row] or {}
                table.insert(labels_by_line[row], label.label)
              end
            end
            for row, labels in pairs(labels_by_line) do
              vim.api.nvim_buf_set_extmark(bufnr, closing_labels_ns, row, 0, {
                virt_text = { { "// " .. table.concat(labels, ", "), "Comment" } },
                virt_text_pos = "eol",
              })
            end
          end,
        },
        capabilities = {
          textDocument = {
            completion = {
              completionList = { applyKindSupport = false },
            },
          },
        },
      })
      vim.lsp.enable("dartls")

      -- LSP colors (e.g. Colors.indigo): Nerd Font apple (nf-fa-apple) before the text instead of a painted background
      vim.lsp.document_color.enable(true, nil, { style = '\u{ee15}  ' })



      -- 3. Your standard attach behavior for auto-formatting
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('my.lsp', { clear = true }),
        callback = function(ev)
          local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
          if not client then return end

          -- Auto-format ("lint") on save.
          if not client:supports_method('textDocument/willSaveWaitUntil') then
            -- format the current buffer on save
            vim.api.nvim_create_autocmd('BufWritePre', {
              group = vim.api.nvim_create_augroup('my.lsp.format', { clear = false }),
              buffer = ev.buf,
              callback = function()
                if client:is_stopped() then return true end -- server gone: remove this stale hook
                -- checked at save, not attach: dartls announces formatting only after attaching
                if not client:supports_method('textDocument/formatting', ev.buf) then return end
                vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, timeout_ms = 1000 })
              end,
            })
          end
        end,
      })

      -------------------------------------------------------------------------------------------------

      vim.lsp.config.texlab = {
        capabilities = capabilities,
        -- If you have a custom on_attach function for standard LSP keybinds (like 'gd' for definition), attach it here:
        -- on_attach = your_custom_on_attach,
        -- capabilities = your_custom_capabilities,

        settings = {
          texlab = {
            -- 1. Enable the linter.
            -- (chktex is already in your PATH because you installed the full TeX Live)
            chktex = {
              onOpenAndSave = true,
              onEdit = true,
            },

            -- 2. Enable the formatter.
            -- (latexindent is also already in your PATH)
            latexFormatter = "latexindent",
            formatterLineLength = 80,

            -- 3. Disable Texlab's internal build system.
            -- We keep these set to 'false' because VimTeX handles the continuous compilation
            -- and Zathura syncing much better!
            build = {
              executable = "latexmk",
              args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
              onSave = false,
              forwardSearchAfter = false,
            },
          }
        }
      }
      vim.lsp.enable("texlab")
    end,
  }
}
