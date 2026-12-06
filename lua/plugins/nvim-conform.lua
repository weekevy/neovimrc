-- Formatting with external formatters (works even when the LSP has no formatter).
-- Manual only: <leader>lf. Set format_on_save to a table to enable on-save.
return {
  'stevearc/conform.nvim',
  event = 'VeryLazy',
  dependencies = {
    -- Installs formatter binaries through Mason
    { 'zapling/mason-conform.nvim' },
  },
  opts = {
    formatters_by_ft = {
      c = { 'clang-format' },
      cpp = { 'clang-format' },
      python = { 'ruff_format' },
      lua = { 'stylua' },
      sh = { 'shfmt' },
      bash = { 'shfmt' },
    },
    format_on_save = false,
  },
  config = function(_, opts)
    require('conform').setup(opts)

    require('mason-conform').setup({
      ensure_installed = {
        'clang-format',
        'ruff',
        'stylua',
        'shfmt',
      },
    })

    vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
  end,
}
