-- Mason package manager.
-- Loaded early so its bin directory is on PATH before lint/format plugins run.
return {
  'williamboman/mason.nvim',
  lazy = false,
  config = function()
    require('mason').setup()
  end,
}
