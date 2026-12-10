local WIDTH = 100

-- Wrapwidth wraps by inserting padding (inline virtual text) at each wrap point,
-- sized for the gutter + window width it measured at the time. If the gutter
-- changes width without an event the plugin watches (e.g. statuscol's
-- diagnostic segment appearing when marksman reports something), the padding
-- is off by that amount and every wrapped row drifts further right.
-- Re-apply whenever the measured width no longer matches the window.
local function rewrap(win, force)
  win = win or vim.api.nvim_get_current_win()
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  local buf = vim.api.nvim_win_get_buf(win)
  local state = vim.b[buf].wrapwidth
  if type(state) ~= "table" then
    return
  end
  local info = vim.fn.getwininfo(win)[1]
  if not force and state.to == info.textoff and state.wd == info.width then
    return
  end
  vim.api.nvim_win_call(win, function()
    -- Re-running `Wrapwidth 100` alone is a no-op for unchanged lines, so reset first
    vim.cmd("silent Wrapwidth 0")
    vim.cmd("silent Wrapwidth " .. WIDTH)
  end)
end

local function apply()
  -- Ensures that we don't break words in half.
  vim.opt_local.linebreak = true
  vim.cmd("Wrapwidth " .. WIDTH)
end

return {
  "rickhowe/wrapwidth",
  ft = "markdown",
  keys = {
    { "<leader>mw", function() rewrap(nil, true) end, desc = "Re-wrap Buffer", ft = "markdown" },
  },
  config = function()
    local group = vim.api.nvim_create_augroup("user_wrapwidth", { clear = true })
    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      pattern = "markdown",
      callback = apply,
    })
    -- Apply to current buffer if it's already markdown
    if vim.bo.filetype == "markdown" then
      apply()
    end

    -- The gutter's new width is only known after a redraw, so check shortly
    -- after anything that can change it, plus on CursorHold as a catch-all.
    vim.api.nvim_create_autocmd({ "DiagnosticChanged", "LspAttach", "BufWinEnter", "WinResized" }, {
      group = group,
      callback = function()
        vim.defer_fn(function() rewrap() end, 50)
      end,
    })
    vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
      group = group,
      callback = function() rewrap() end,
    })
  end,
}
