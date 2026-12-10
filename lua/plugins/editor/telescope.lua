return {
  "nvim-telescope/telescope.nvim",
  tag = "v0.2.1",
  cmd = "Telescope",
  keys = {
    -- <leader>s: search (LazyVim layout); <leader>f* finders live in which-key.lua
    { "<leader>sd", "<cmd>Telescope diagnostics bufnr=0<CR>", desc = "Buffer Diagnostics" },
    { "<leader>sD", "<cmd>Telescope diagnostics<CR>", desc = "Workspace Diagnostics" },
    { "<leader>sh", "<cmd>Telescope help_tags<CR>", desc = "Help Pages" },
    { "<leader>sk", "<cmd>Telescope keymaps<CR>", desc = "Keymaps" },
    { "<leader>sm", "<cmd>Telescope marks<CR>", desc = "Marks" },
    { "<leader>sR", "<cmd>Telescope resume<CR>", desc = "Resume Last Search" },
    { '<leader>s"', "<cmd>Telescope registers<CR>", desc = "Registers" },
    { "<leader>sb", "<cmd>Telescope current_buffer_fuzzy_find<CR>", desc = "Search Buffer" },
  },
  dependencies = {
    "nvim-lua/plenary.nvim",
    {
      "nvim-telescope/telescope-fzf-native.nvim",
      build = "make",
    },
  },
  config = function()
    local telescope = require("telescope")

    telescope.setup({
      defaults = {
        file_ignore_patterns = { "%.git/", "%.class$", "build/", "target/", "%.jar$" },
      },
      extensions = {
        -- fzf-native swaps Telescope's default fuzzy sorter for one that
        -- understands fzf's extended search syntax, e.g.
        --   term$   suffix match      ^term   prefix match
        --   'term   exact match       !term   inverse match
        --   a | b   OR across terms
        fzf = {
          fuzzy = true,
          override_generic_sorter = true,
          override_file_sorter = true,
          case_mode = "smart_case",
        },
      },
    })

    -- Must be loaded after setup() so the fzf sorter actually takes over.
    telescope.load_extension("fzf")
  end,
}
