-- Format on save, LazyVim-style: `vim.g.autoformat` (global) and
-- `vim.b.autoformat` (buffer) switch it off; toggle with <leader>uf / <leader>uF.
local function autoformat_enabled(buf)
  buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
  local b = vim.b[buf].autoformat
  if b ~= nil then
    return b
  end
  return vim.g.autoformat ~= false
end

-- Notes in the Obsidian vault shouldn't be rewritten by prettier on every save;
-- <leader>uF turns it back on for a single buffer.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function(args)
    vim.b[args.buf].autoformat = false
  end,
})

return {
  "stevearc/conform.nvim",
  event = "BufWritePre",
  cmd = "ConformInfo",
  init = function()
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      callback = function()
        Snacks.toggle({
          name = "Auto Format (Global)",
          get = function() return vim.g.autoformat ~= false end,
          set = function(state) vim.g.autoformat = state end,
        }):map("<leader>uf")
        Snacks.toggle({
          name = "Auto Format (Buffer)",
          get = function() return autoformat_enabled() end,
          set = function(state) vim.b.autoformat = state end,
        }):map("<leader>uF")
      end,
    })
  end,
  config = function()
    require("conform").setup({
      -- Only formatters for languages enabled on this machine (see config.languages)
      formatters_by_ft = require("config.languages").formatters_by_ft(),
      default_format_opts = {
        timeout_ms = 3000,
        lsp_format = "fallback",
      },
      format_on_save = function(buf)
        if not autoformat_enabled(buf) then
          return
        end
        -- ktlint starts a JVM, give it longer
        return { timeout_ms = vim.bo[buf].filetype == "kotlin" and 10000 or 3000 }
      end,
      formatters = {
        shfmt = {
          prepend_args = { "-i", "4" },
        },
        ["google-java-format"] = {
          prepend_args = { "--aosp" },
        },
        ktlint = {
          timeout_ms = 10000,
        },
        sql_formatter = {
          command = "sql-formatter",
        },
      },
    })
  end,
}
