return {
  "luukvbaal/statuscol.nvim",
  lazy = false,
  config = function()
    local builtin = require("statuscol.builtin")
    require("statuscol").setup({
      relculright = true,
      segments = {
        { text = { builtin.foldfunc }, click = "v:lua.ScFa" },
        {
          -- "diagnostic.signs" matches both the old "diagnostic/signs" and Neovim 0.12's
          -- "nvim.<ns>.diagnostic.signs" namespace names
          sign = { namespace = { "diagnostic.signs" }, maxwidth = 1, auto = true },
          click = "v:lua.ScSa",
        },
        {
          text = { builtin.lnumfunc, " " },
          condition = { true, builtin.not_empty },
          click = "v:lua.ScLa",
        },
        {
          sign = { namespace = { "gitsigns" }, maxwidth = 1, auto = false, colwidth = 1 },
          click = "v:lua.ScSa",
        },
      },
    })
  end,
}
