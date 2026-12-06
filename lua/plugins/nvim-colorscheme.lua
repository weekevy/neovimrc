-- Colorschemes. The plugins are lazy: lazy.nvim loads the one that provides
-- the selected colorscheme when `:colorscheme` runs. `:Theme` lists them.
return {
	{
		"folke/tokyonight.nvim",
		lazy = true,
		priority = 1000,
		opts = {
			style = "storm",
			transparent = false,
			terminal_colors = true,
			styles = {
				comments = { italic = false },
				keywords = { italic = false },
				sidebars = "dark",
				floats = "dark",
			},
		},
	},

	{
		"rose-pine/neovim",
		name = "rose-pine",
		lazy = true,
		priority = 1000,
		opts = {
			disable_background = false,
		},
	},

	{
		"catppuccin/nvim",
		name = "catppuccin",
		lazy = true,
		priority = 1000,
		opts = {
			flavour = "mocha",
		},
	},

	{
		"rebelot/kanagawa.nvim",
		lazy = true,
		priority = 1000,
		opts = {
			theme = "wave",
		},
	},

	{
		"ellisonleao/gruvbox.nvim",
		lazy = true,
		priority = 1000,
		opts = {},
	},

	{
		"sainnhe/everforest",
		lazy = true,
		priority = 1000,
		init = function()
			vim.g.everforest_background = "hard"
		end,
	},

	{
		"EdenEast/nightfox.nvim",
		lazy = true,
		priority = 1000,
		opts = {},
	},

	{
		"scottmckendry/cyberdream.nvim",
		lazy = true,
		priority = 1000,
		opts = {},
	},

	{
		"olivercederborg/poimandres.nvim",
		lazy = true,
		priority = 1000,
		opts = {},
	},

	{
		"navarasu/onedark.nvim",
		lazy = true,
		priority = 1000,
		opts = {
			style = "dark",
		},
	},

	{
		"Mofiqul/dracula.nvim",
		lazy = true,
		priority = 1000,
		opts = {},
	},

	{
		"ribru17/bamboo.nvim",
		lazy = true,
		priority = 1000,
		opts = {},
	},

	{
		"slugbyte/lackluster.nvim",
		lazy = true,
		priority = 1000,
		opts = {},
	},
}
