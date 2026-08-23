-- sidekick.nvim — run any AI CLI (Claude, Copilot, Gemini, Grok, …) in a
-- side panel and pipe editor context to it. Replaces the old dedicated
-- claudecode.nvim setup with a generic, tool-agnostic integration.
--
-- The `<leader>a` prefix is kept as the "AI" group so the muscle memory from
-- the previous Claude Code keymaps mostly carries over.
return {
  "folke/sidekick.nvim",
  dependencies = {
    -- snacks powers the tool/prompt picker UI (already installed).
    "folke/snacks.nvim",
  },
  opts = {
    cli = {
      -- Terminal multiplexer keeps CLI sessions alive across nvim restarts.
      -- Left disabled so no tmux/zellij install is required; sidekick falls
      -- back to a built-in terminal. Flip `enabled = true` (and pick a
      -- backend) if you run inside tmux or zellij.
      mux = {
        backend = "tmux",
        enabled = false,
      },
    },
  },
  keys = {
    -- Group label for which-key.
    { "<leader>a", group = "AI", desc = "AI/Sidekick" },

    { "<leader>aa", function() require("sidekick.cli").toggle() end, desc = "Toggle CLI" },
    {
      "<leader>ac",
      function() require("sidekick.cli").toggle({ name = "claude", focus = true }) end,
      desc = "Toggle Claude",
    },
    { "<leader>as", function() require("sidekick.cli").select() end, desc = "Select CLI" },
    { "<leader>ad", function() require("sidekick.cli").close() end, desc = "Detach CLI session" },
    { "<leader>ap", function() require("sidekick.cli").prompt() end, mode = { "n", "x" }, desc = "Select Prompt" },

    -- Send editor context to the active CLI.
    { "<leader>ab", function() require("sidekick.cli").send({ msg = "{file}" }) end, desc = "Send File" },
    {
      "<leader>at",
      function() require("sidekick.cli").send({ msg = "{this}" }) end,
      mode = { "n", "x" },
      desc = "Send This",
    },
    {
      "<leader>av",
      function() require("sidekick.cli").send({ msg = "{selection}" }) end,
      mode = { "x" },
      desc = "Send Visual Selection",
    },

    -- Jump straight into the CLI window from anywhere.
    {
      "<c-.>",
      function() require("sidekick.cli").focus() end,
      mode = { "n", "t", "i", "x" },
      desc = "Focus Sidekick CLI",
    },
  },
}
