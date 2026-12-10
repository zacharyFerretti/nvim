return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "echasnovski/mini.icons", "folke/trouble.nvim" },
  event = "VeryLazy",
  opts = function()
    local icons = {
      diagnostics = { error = "\u{f057} ", warn = "\u{f071} ", hint = "\u{f0eb} ", info = "\u{f05a} " },
      git = { added = "\u{f0fe} ", modified = "\u{f14b} ", removed = "\u{f146} " },
    }

    -- Code breadcrumbs (Class > method) from LSP document symbols, as in LazyVim
    local symbols = require("trouble").statusline({
      mode = "symbols",
      groups = {},
      title = false,
      filter = { range = true },
      format = "{kind_icon}{symbol.name:Normal}",
      hl_group = "lualine_c_normal",
    })

    return {
      options = {
        theme = "iceberg",
        globalstatus = vim.o.laststatus == 3,
        section_separators = { left = "\u{e0bc}", right = "\u{e0ba}" },
        component_separators = "",
        disabled_filetypes = {
          statusline = { "dashboard" },
        },
        show_filename_only = false,
      },
      sections = {
        lualine_c = {
          { "diagnostics", symbols = icons.diagnostics },
          { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
          { "filename", path = 1 },
          {
            symbols.get,
            cond = function() return vim.b.trouble_lualine ~= false and symbols.has() end,
          },
        },
        lualine_x = {
          {
            function() return "recording @" .. vim.fn.reg_recording() end,
            cond = function() return vim.fn.reg_recording() ~= "" end,
            color = { fg = "#ff5555", gui = "bold" },
          },
          {
            require("lazy.status").updates,
            cond = require("lazy.status").has_updates,
            color = function() return { fg = Snacks.util.color("Special") } end,
          },
          {
            "diff",
            symbols = icons.git,
            source = function()
              local gitsigns = vim.b.gitsigns_status_dict
              if gitsigns then
                return { added = gitsigns.added, modified = gitsigns.changed, removed = gitsigns.removed }
              end
            end,
          },
        },
      },
      extensions = { "neo-tree", "lazy", "trouble" },
    }
  end,
}
