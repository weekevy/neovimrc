

local function ColorMyPencils(color)
	color = color or "rose-pine"
	vim.cmd.colorscheme(color)

	-- Very dark gray background (almost black)
	vim.api.nvim_set_hl(0, "Normal", { bg = "#0d0d0d" })
	vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#0d0d0d" })

	vim.opt.list = false
end

return {
	{
		"folke/tokyonight.nvim",
		config = function()
			require("tokyonight").setup({
				style = "storm",
				transparent = false,
				terminal_colors = true,
				styles = {
					comments = { italic = false },
					keywords = { italic = false },
					sidebars = "dark",
					floats = "dark",
				},
			})
		end,
	},

	{
		"rose-pine/neovim",
		name = "rose-pine",
		config = function()
			require("rose-pine").setup({
				disable_background = false,
			})

			ColorMyPencils("rose-pine")
		end,
	},
}
