-- Async linting outside of LSP diagnostics
return {
  'mfussenegger/nvim-lint',
  event = { 'BufReadPost', 'BufNewFile' },
  dependencies = {
    -- Installs linter binaries through Mason
    { 'rshkarin/mason-nvim-lint' },
  },
  config = function()
    local lint = require('lint')

    lint.linters_by_ft = {
      python = { 'ruff' },
      sh = { 'shellcheck' },
      bash = { 'shellcheck' },
    }

    require('mason-nvim-lint').setup({
      ensure_installed = {
        'ruff',
        'shellcheck',
      },
    })

    vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
      callback = function()
        lint.try_lint()
      end,
    })

    -- Lint the buffer that triggered the plugin load as well.
    vim.schedule(function()
      lint.try_lint()
    end)
  end,
}
