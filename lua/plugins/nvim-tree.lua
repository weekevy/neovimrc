
return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons", -- optional icons
    "MunifTanjim/nui.nvim",
  },
  config = function()
    require("neo-tree").setup({
      sources = { "filesystem" }, -- only show files
      close_if_last_window = false,
      migrate_legacy_commands = false, -- no migration
      filesystem = {
        hijack_netrw_behavior = "disabled", -- don’t auto open
        follow_current_file = { enabled = false },
      },
      enable_diagnostics = false,
    })
  end,
}
