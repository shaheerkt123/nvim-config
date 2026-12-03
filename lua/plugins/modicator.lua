return {
  "mawkler/modicator.nvim",
  dependencies = {
    "catppuccin",
    "nvim-lualine/lualine.nvim",
  },
  init = function()
    vim.opt.cursorline = true
    vim.opt.number = true
    vim.opt.termguicolors = true
  end,
  opts = {
    show_warnings = false,
    integration = {
      lualine = {
        enabled = true,
      },
    },
  },
}
