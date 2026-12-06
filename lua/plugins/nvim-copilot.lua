-- GitHub Copilot inline suggestions (ghost text).
-- After installing, run :Copilot auth once to sign in.
return {
  'zbirenbaum/copilot.lua',
  cmd = 'Copilot',
  -- Load on file open too, so the server is ready before you start typing
  event = { 'BufReadPost', 'InsertEnter' },
  opts = {
    suggestion = {
      enabled = true,
      auto_trigger = true,
      debounce = 75,
      -- Keep ghost text visible even when the completion menu is open
      hide_during_completion = false,
      -- Show suggestions after accepting a completion as well
      trigger_on_accept = true,
      keymap = {
        -- Alt-based keys avoid fighting <Tab>/<C-y> used by completion
        accept = '<M-l>',
        accept_word = '<M-w>',
        accept_line = false,
        next = '<M-]>',
        prev = '<M-[>',
        dismiss = '<C-]>',
        toggle_auto_trigger = false,
      },
    },
    panel = {
      enabled = true,
      auto_refresh = false,
    },
    filetypes = {
      ['*'] = true,
      gitcommit = false,
      gitrebase = false,
      ['.'] = false, -- ignore unnamed/scratch buffers
    },
  },
  config = function(_, opts)
    require('copilot').setup(opts)

    -- Default links to Comment, which is very dim on our dark background.
    -- Make the inline ghost text clearly visible.
    vim.api.nvim_set_hl(0, 'CopilotSuggestion', { fg = '#a0a0a0', italic = true })
  end,
}
