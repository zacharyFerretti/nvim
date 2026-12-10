return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    lazy = false,
    config = function()
      local ts_runtime = require("nvim-treesitter.install").get_package_path("runtime")
      vim.opt.rtp:prepend(ts_runtime)

      -- Parsers for every known language (highlighting is runtime-independent, so
      -- it stays on even for languages disabled in config.languages)
      require("nvim-treesitter.install").install(require("config.languages").treesitter_parsers())

      -- Start treesitter highlighting on every buffer with a parser
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if lang and pcall(vim.treesitter.language.inspect, lang) then
            vim.treesitter.start(args.buf, lang)
          end
        end,
      })
    end,
  },

  -- Jump between functions / classes / parameters: ]f [f ]c [c ]a [a (+ uppercase for ends)
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = "VeryLazy",
    config = function()
      require("nvim-treesitter-textobjects").setup({ move = { set_jumps = true } })

      local moves = {
        goto_next_start = { ["]f"] = "@function.outer", ["]c"] = "@class.outer", ["]a"] = "@parameter.inner" },
        goto_next_end = { ["]F"] = "@function.outer", ["]C"] = "@class.outer", ["]A"] = "@parameter.inner" },
        goto_previous_start = { ["[f"] = "@function.outer", ["[c"] = "@class.outer", ["[a"] = "@parameter.inner" },
        goto_previous_end = { ["[F"] = "@function.outer", ["[C"] = "@class.outer", ["[A"] = "@parameter.inner" },
      }
      for method, keymaps in pairs(moves) do
        for key, query in pairs(keymaps) do
          local desc = query:gsub("@", ""):gsub("%..*", "")
          desc = desc:sub(1, 1):upper() .. desc:sub(2)
          desc = (key:sub(1, 1) == "[" and "Prev " or "Next ") .. desc
          desc = desc .. (key:sub(2, 2) == key:sub(2, 2):upper() and " End" or " Start")
          vim.keymap.set({ "n", "x", "o" }, key, function()
            -- keep ]c / [c for diff hunks in diff mode
            if vim.wo.diff and key:find("[cC]") then
              return vim.cmd("normal! " .. key)
            end
            require("nvim-treesitter-textobjects.move")[method](query, "textobjects")
          end, { desc = desc, silent = true })
        end
      end
    end,
  },

  -- Pin the enclosing function/class header at the top of the window
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = { mode = "cursor", max_lines = 3 },
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        callback = function()
          Snacks.toggle({
            name = "Treesitter Context",
            get = function() return require("treesitter-context").enabled() end,
            set = function(state)
              if state then
                require("treesitter-context").enable()
              else
                require("treesitter-context").disable()
              end
            end,
          }):map("<leader>uC")
        end,
      })
    end,
  },

  -- Auto-close and rename HTML/JSX tags
  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },
}
