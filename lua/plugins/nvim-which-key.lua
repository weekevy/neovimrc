-- Discover leader mappings as you type
return {
  'folke/which-key.nvim',
  event = 'VeryLazy',
  init = function()
    -- Give which-key a chance to pop up before a partial mapping times out.
    vim.o.timeoutlen = 300
  end,
  opts = {
    preset = 'classic',
    win = { border = 'rounded' },
  },
  config = function(_, opts)
    require('which-key').setup(opts)
    require('which-key').add({
      { '<leader>a', group = 'AI / Copilot' },
      { '<leader>f', group = 'Find' },
      { '<leader>g', group = 'Git' },
      { '<leader>gh', group = 'Git hunks' },
      { '<leader>h', group = 'Harpoon' },
      { '<leader>l', group = 'LSP' },
      { '<leader>p', group = 'Pick' },
      { '<leader>q', group = 'Quickfix' },
      { '<leader>s', group = 'Split' },
      { '<leader>x', group = 'Diagnostics / Trouble' },
      { '<leader>w', group = 'Write / quit' },
    })
  end,
}
