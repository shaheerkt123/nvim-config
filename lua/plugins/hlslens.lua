return {
  "kevinhwang91/nvim-hlslens",
  keys = {
    {
      "n",
      [[<Cmd>execute('normal! ' . v:count1 . 'n')<CR>zzzv<Cmd>lua require('hlslens').start()<CR>]],
      desc = "Next search match (centered + hlslens)",
    },
    {
      "N",
      [[<Cmd>execute('normal! ' . v:count1 . 'N')<CR>zzzv<Cmd>lua require('hlslens').start()<CR>]],
      desc = "Previous search match (centered + hlslens)",
    },
    {
      "*",
      [[*<Cmd>lua require('hlslens').start()<CR>]],
      desc = "Search word forward (hlslens)",
    },
    {
      "#",
      [[#<Cmd>lua require('hlslens').start()<CR>]],
      desc = "Search word backward (hlslens)",
    },
    {
      "g*",
      [[g*<Cmd>lua require('hlslens').start()<CR>]],
      desc = "Search partial word forward (hlslens)",
    },
    {
      "g#",
      [[g#<Cmd>lua require('hlslens').start()<CR>]],
      desc = "Search partial word backward (hlslens)",
    },
  },
  opts = {},
}
