return {
  {
    "williamboman/mason.nvim",
    build = ":MasonUpdate",
    config = function()
      require("mason").setup()
    end,
  },

  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "mason.nvim" },
    config = function()
      -- Only install servers for languages enabled on this machine (see config.languages)
      require("mason-lspconfig").setup({
        ensure_installed = require("config.languages").lsp_servers(),
        -- Servers are enabled explicitly in nvim-lspconfig below, so per-machine
        -- disabled languages stay off even if their server is still installed
        -- (and jdtls stays with nvim-jdtls).
        automatic_enable = false,
      })
    end,
  },

  -- Formatters for enabled languages, installed through Mason like the LSPs.
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason.nvim" },
    opts = function()
      return { ensure_installed = require("config.languages").mason_tools() }
    end,
  },

  {
    "neovim/nvim-lspconfig",
    dependencies = { "mason-lspconfig.nvim", "hrsh7th/cmp-nvim-lsp" },
    config = function()
      -- Advertise nvim-cmp's completion capabilities (snippets, resolve, ...) to every server
      vim.lsp.config("*", {
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
      })

      -- Inline diagnostics (off by default since Neovim 0.11), matching LazyVim
      local icons = { Error = "\u{f057} ", Warn = "\u{f071} ", Hint = "\u{f0eb} ", Info = "\u{f05a} " }
      vim.diagnostic.config({
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
        float = { border = "rounded", source = "if_many" },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = icons.Error,
            [vim.diagnostic.severity.WARN] = icons.Warn,
            [vim.diagnostic.severity.HINT] = icons.Hint,
            [vim.diagnostic.severity.INFO] = icons.Info,
          },
        },
      })

      -- Enable servers for enabled languages only
      vim.lsp.enable(require("config.languages").lsp_servers())
      -- 2026-06-03: Disable lspconfig's jdtls to prevent duplicate instance (nvim-jdtls in ftplugin/java.lua manages it)
      vim.lsp.enable("jdtls", false)

      -- Keybindings on LSP attach
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local buf = args.buf
          local function map(lhs, rhs, desc, opts)
            vim.keymap.set("n", lhs, rhs, vim.tbl_extend("force", { buffer = buf, desc = desc }, opts or {}))
          end
          map("gd", vim.lsp.buf.definition, "Go to Definition")
          map("K", vim.lsp.buf.hover, "Hover Documentation")
          map("<leader>ca", vim.lsp.buf.code_action, "Code Action")
          -- map("<leader>rn", vim.lsp.buf.rename, "Rename Symbol")
          map("<leader>cn", vim.lsp.buf.rename, "Rename Symbol")
          -- nowait: don't stall waiting for Neovim's built-in grr/gra/grn/gri
          map("gr", vim.lsp.buf.references, "Find References", { nowait = true })
          -- map("<leader>d", vim.diagnostic.open_float, "Line Diagnostics")
          map("<leader>cd", vim.diagnostic.open_float, "Line Diagnostics")
          map("<leader>cg", vim.lsp.buf.definition, "Go to Definition")
          map("<leader>cu", function()
            require("telescope.builtin").lsp_references({
              include_declaration = false,
            })
          end, "Usages")

          -- LazyVim extras
          map("gI", vim.lsp.buf.implementation, "Go to Implementation")
          map("gy", vim.lsp.buf.type_definition, "Go to Type Definition")
          map("gD", vim.lsp.buf.declaration, "Go to Declaration")
          map("gK", vim.lsp.buf.signature_help, "Signature Help")
          map("<leader>cR", function() Snacks.rename.rename_file() end, "Rename File")
          map("<leader>ss", "<cmd>Telescope lsp_document_symbols<CR>", "Document Symbols")
          map("<leader>sS", "<cmd>Telescope lsp_dynamic_workspace_symbols<CR>", "Workspace Symbols")
        end,
      })

      -- Lua-specific config for Neovim globals
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = { globals = { "vim", "Snacks" } },
            workspace = { library = vim.api.nvim_get_runtime_file("", true) },
          },
        },
      })
    end,
  },
}
