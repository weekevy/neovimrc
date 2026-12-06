-- Keep the tmux window name in sync with the current Neovim buffer, so the
-- status bar shows the file being edited instead of just "nvim".
local M = {}

function M.setup()
	if vim.env.TMUX == nil or vim.env.TMUX_PANE == nil then
		return
	end

	local pane = vim.env.TMUX_PANE
	local group = vim.api.nvim_create_augroup("tmux.window-name", { clear = true })

	local function tmux(...)
		vim.system({ "tmux", ... }, { detach = true })
	end

	local function rename()
		-- Leave special buffers (terminal, help, prompt, ...) alone.
		if vim.bo.buftype ~= "" then
			return
		end

		local name = vim.fn.expand("%:t")
		if name == "" then
			name = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
		end
		if name == "" then
			name = "nvim"
		end

		-- Stop tmux from overwriting the name with the foreground command.
		tmux("set-window-option", "-t", pane, "automatic-rename", "off")
		tmux("rename-window", "-t", pane, name)
	end

	vim.api.nvim_create_autocmd({ "BufEnter", "BufFilePost", "VimEnter" }, {
		group = group,
		callback = rename,
	})

	-- Hand the window name back to tmux when Neovim exits.
	vim.api.nvim_create_autocmd("VimLeavePre", {
		group = group,
		callback = function()
			tmux("set-window-option", "-t", pane, "automatic-rename", "on")
		end,
	})
end

return M
