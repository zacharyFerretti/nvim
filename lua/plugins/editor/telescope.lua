return {
  "nvim-telescope/telescope.nvim",
  tag = "v0.2.1",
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
