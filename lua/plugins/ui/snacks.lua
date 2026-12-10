-- snacks.nvim: LazyVim's UI/QoL toolkit. Here it drives the animations (smooth
-- scrolling, animated indent scope, dimming), vim.ui.input/select, LSP word
-- highlights, zen mode, lazygit, a terminal, and the <leader>u toggles.
-- Telescope stays the main picker; snacks' picker only backs vim.ui.select.
return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  ---@type snacks.Config
  opts = {
    -- Shared animation settings (scroll/indent/dim use these unless overridden)
    animate = {
      enabled = true,
      fps = 120,
      easing = "outQuad",
    },
    scroll = {
      enabled = true,
      animate = {
        duration = { step = 10, total = 180 },
        easing = "outQuad",
      },
      -- faster when the motion is repeated (holding j/k, <C-d> spam)
      animate_repeat = {
        delay = 100,
        duration = { step = 5, total = 50 },
        easing = "linear",
      },
    },
    indent = {
      enabled = true,
      indent = { char = "│", only_scope = false, only_current = false },
      -- the current scope draws itself in, line by line
      animate = {
        enabled = true,
        style = "out",
        easing = "linear",
        duration = { step = 15, total = 400 },
      },
      scope = { enabled = true, char = "│", underline = false, hl = "Function" },
      -- rounded "chunk" box around the scope under the cursor
      chunk = {
        enabled = true,
        hl = "Function",
        char = { corner_top = "╭", corner_bottom = "╰", horizontal = "─", vertical = "│", arrow = "▶" },
      },
    },
    dim = {
      animate = {
        enabled = true,
        easing = "outQuad",
        duration = { step = 20, total = 300 },
      },
    },
    scope = { enabled = true },
    words = { enabled = true, debounce = 150 },
    bigfile = { enabled = true },
    quickfile = { enabled = true },
    input = { enabled = true },
    picker = { enabled = true, ui_select = true },
    zen = {}, -- dims everything around the centered window
    styles = {
      input = { border = "rounded" },
      lazygit = { border = "rounded" },
      terminal = { border = "rounded" },
    },
  },
  keys = {
    -- Git
    { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
    { "<leader>gl", function() Snacks.lazygit.log() end, desc = "Lazygit Log" },
    { "<leader>gf", function() Snacks.lazygit.log_file() end, desc = "Lazygit File History" },
    { "<leader>gb", function() Snacks.git.blame_line() end, desc = "Git Blame Line" },
    { "<leader>gB", function() Snacks.gitbrowse() end, desc = "Git Browse (open)", mode = { "n", "x" } },

    -- LSP reference jumps (snacks.words)
    { "]]", function() Snacks.words.jump(vim.v.count1) end, desc = "Next Reference", mode = "n" },
    { "[[", function() Snacks.words.jump(-vim.v.count1) end, desc = "Prev Reference", mode = "n" },

    -- Terminal
    { "<C-/>", function() Snacks.terminal() end, desc = "Toggle Terminal", mode = { "n", "t" } },
    { "<C-_>", function() Snacks.terminal() end, desc = "which_key_ignore", mode = { "n", "t" } },

    -- Buffers / scratch
    { "<leader>bd", function() Snacks.bufdelete() end, desc = "Delete Buffer" },
    { "<leader>.", function() Snacks.scratch() end, desc = "Toggle Scratch Buffer" },
    { "<leader>S", function() Snacks.scratch.select() end, desc = "Select Scratch Buffer" },
  },
  init = function()
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      callback = function()
        -- Toggles show their on/off state in which-key
        Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
        Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
        Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
        Snacks.toggle.line_number():map("<leader>ul")
        Snacks.toggle.diagnostics():map("<leader>ud")
        Snacks.toggle.inlay_hints():map("<leader>uh")
        Snacks.toggle.treesitter():map("<leader>uU")
        Snacks.toggle
          .option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 1, name = "Conceal" })
          :map("<leader>uc")
        Snacks.toggle.indent():map("<leader>ui")
        Snacks.toggle.dim():map("<leader>uD")
        Snacks.toggle.animate():map("<leader>ua")
        Snacks.toggle.scroll():map("<leader>uS")
        Snacks.toggle.words():map("<leader>uW")
        Snacks.toggle.zen():map("<leader>uz")
        Snacks.toggle.zoom():map("<leader>wm"):map("<leader>uZ")
      end,
    })
  end,
}
