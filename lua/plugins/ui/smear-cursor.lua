-- Animated "smear" trail when the cursor jumps (LazyVim's ui.smear-cursor extra).
-- Renders with terminal glyphs, so it works in Kitty/tmux; skipped in Neovide,
-- which has its own cursor animation.
return {
  "sphamba/smear-cursor.nvim",
  event = "VeryLazy",
  cond = vim.g.neovide == nil,
  opts = {
    cursor_color = "none", -- follow the cursor's own highlight
    smear_between_buffers = true,
    smear_between_neighbor_lines = true,
    scroll_buffer_space = true, -- smear along with snacks.scroll
    smear_insert_mode = true,
    -- a bit snappier than the defaults, but still a visible trail
    stiffness = 0.8,
    trailing_stiffness = 0.5,
    damping = 0.85,
    distance_stop_animating = 0.5,
  },
  init = function()
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      callback = function()
        Snacks.toggle({
          name = "Smear Cursor",
          get = function() return require("smear_cursor").enabled end,
          set = function(state) require("smear_cursor").enabled = state end,
        }):map("<leader>uM")
      end,
    })
  end,
}
