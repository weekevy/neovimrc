-- Colorscheme picker with persistence.
--
--   :theme / :Theme      open the picker
--   :Theme <name>        apply a theme directly
--
-- The selected theme is written to stdpath("state")/theme and restored on the
-- next start. With no saved theme the original default (Rose Pine) is used.
--
-- The picker previews themes live: moving the cursor applies the theme
-- immediately, <CR> keeps it, and q / <Esc> restores the previous one.
local M = {}

M.default = "rose-pine"

-- `id` is the colorscheme name, so variants are separate entries.
M.themes = {
	{ id = "rose-pine", label = "Rose Pine" },
	{ id = "rose-pine-moon", label = "Rose Pine Moon" },
	{ id = "rose-pine-dawn", label = "Rose Pine Dawn" },
	{ id = "tokyonight-storm", label = "Tokyo Night Storm" },
	{ id = "tokyonight-night", label = "Tokyo Night" },
	{ id = "catppuccin-mocha", label = "Catppuccin Mocha" },
	{ id = "catppuccin-macchiato", label = "Catppuccin Macchiato" },
	{ id = "kanagawa-wave", label = "Kanagawa Wave" },
	{ id = "kanagawa-dragon", label = "Kanagawa Dragon" },
	{ id = "gruvbox", label = "Gruvbox" },
	{ id = "everforest", label = "Everforest" },
	{ id = "nightfox", label = "Nightfox" },
	{ id = "nordfox", label = "Nordfox" },
	{ id = "cyberdream", label = "Cyberdream" },
	{ id = "poimandres", label = "Poimandres" },
	{ id = "onedark", label = "One Dark" },
	{ id = "dracula", label = "Dracula" },
	{ id = "bamboo", label = "Bamboo" },
	{ id = "lackluster", label = "Lackluster" },
}

local by_id = {}
for _, theme in ipairs(M.themes) do
	by_id[theme.id] = theme
end

local picker_win = nil
local picker_original = nil
local picker_confirmed = false

local function state_file()
	return vim.fn.stdpath("state") .. "/theme"
end

local function saved_theme()
	local path = state_file()
	if vim.fn.filereadable(path) == 0 then
		return nil
	end

	local lines = vim.fn.readfile(path)
	local id = lines[1] and lines[1]:gsub("%s+$", "") or nil
	return id and by_id[id] and id or nil
end

function M.current()
	local id = vim.g.theme_id
	if id and by_id[id] then
		return id
	end

	local name = vim.g.colors_name
	if name and by_id[name] then
		return name
	end
	return saved_theme() or M.default
end

function M.ids()
	local ids = {}
	for _, theme in ipairs(M.themes) do
		ids[#ids + 1] = theme.id
	end
	return ids
end

-- Rose Pine is very dark by design; keep the original near-black background.
local function apply_extra_highlights()
	if vim.g.theme_id == "rose-pine" then
		vim.api.nvim_set_hl(0, "Normal", { bg = "#0d0d0d" })
		vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#0d0d0d" })
	end
end

function M.apply(id, save)
	local theme = by_id[id]
	if not theme then
		vim.notify("Unknown theme: " .. tostring(id), vim.log.levels.WARN)
		return false
	end

	local previous = vim.g.theme_id
	-- Set this before :colorscheme so the ColorScheme autocmd knows the exact
	-- variant (Rose Pine variants keep vim.g.colors_name at "rose-pine").
	vim.g.theme_id = theme.id

	-- Rose Pine remembers the last variant in its config table, so returning
	-- to the main variant after moon/dawn would keep the old palette.
	if theme.id == "rose-pine" and package.loaded["rose-pine"] then
		pcall(function()
			package.loaded["rose-pine"].setup({ variant = "main" })
		end)
	end

	-- A light variant (e.g. Rose Pine Dawn) flips 'background'. Reset it so
	-- dark themes render correctly when previewing back from a light one.
	vim.o.background = "dark"

	local ok, err = pcall(vim.cmd.colorscheme, theme.id)
	if not ok then
		vim.g.theme_id = previous
		vim.notify(("Could not apply %s: %s"):format(theme.label, err), vim.log.levels.ERROR)
		return false
	end

	-- Some variants (Rose Pine, Kanagawa) keep vim.g.colors_name at the base
	-- name, so remember the exact picker entry separately.
	vim.g.theme_id = theme.id

	-- Also run it here: a colorscheme applied from inside another autocmd
	-- (e.g. WinClosed) does not trigger ColorScheme, so the override is skipped.
	apply_extra_highlights()

	if save then
		local ok_write = pcall(vim.fn.writefile, { theme.id }, state_file())
		if not ok_write then
			vim.notify("Could not save theme preference", vim.log.levels.WARN)
		end
	end

	return true
end

function M.restore()
	local id = saved_theme() or M.default
	if not M.apply(id, false) and id ~= M.default then
		M.apply(M.default, false)
	end
end

local function close_picker()
	if picker_win and vim.api.nvim_win_is_valid(picker_win) then
		vim.api.nvim_win_close(picker_win, true)
	end
	picker_win = nil
end

function M.picker()
	close_picker()

	local current = M.current()
	local lines = {}
	local current_row = 1

	for i, theme in ipairs(M.themes) do
		local marker = theme.id == current and "●" or "○"
		lines[i] = (" %s %s"):format(marker, theme.label)
		if theme.id == current then
			current_row = i
		end
	end

	local bufnr = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
	vim.bo[bufnr].bufhidden = "wipe"
	vim.bo[bufnr].filetype = "theme-picker"
	vim.bo[bufnr].modifiable = false
	vim.bo[bufnr].swapfile = false

	local function render(selected)
		local new_lines = {}
		for i, theme in ipairs(M.themes) do
			local marker = theme.id == selected and "●" or "○"
			new_lines[i] = (" %s %s"):format(marker, theme.label)
		end
		vim.bo[bufnr].modifiable = true
		vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, new_lines)
		vim.bo[bufnr].modifiable = false
		vim.bo[bufnr].modified = false
	end

	local width = 30
	for _, line in ipairs(lines) do
		width = math.max(width, vim.fn.strdisplaywidth(line) + 2)
	end

	local max_height = math.max(5, math.min(15, vim.o.lines - 6))
	local height = math.min(#lines, max_height)
	local row = math.max(1, math.floor((vim.o.lines - height) / 2) - 1)
	local col = math.max(0, math.floor((vim.o.columns - width) / 2))

	picker_original = current
	picker_confirmed = false

	local win = vim.api.nvim_open_win(bufnr, true, {
		relative = "editor",
		width = width,
		height = height,
		row = row,
		col = col,
		style = "minimal",
		border = "rounded",
		title = " Themes ",
		title_pos = "center",
		zindex = 60,
	})
	picker_win = win

	vim.wo[win].cursorline = true
	vim.wo[win].wrap = false
	vim.wo[win].winhl = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:PmenuSel"
	vim.api.nvim_win_set_cursor(win, { current_row, 0 })

	-- Closing without confirming (q, <Esc>, :q, ...) restores the original.
	vim.api.nvim_create_autocmd("WinClosed", {
		pattern = tostring(win),
		once = true,
		callback = function()
			if picker_win == win then
				picker_win = nil
			end
			local original = picker_original
			local confirmed = picker_confirmed
			picker_original = nil
			picker_confirmed = false
			if not confirmed and original then
				-- Defer so ColorScheme fires normally: applying a colorscheme
				-- from inside this (non-nested) autocmd skips ColorScheme.
				vim.schedule(function()
					if picker_win == nil then
						M.apply(original, false)
					end
				end)
			end
		end,
	})

	local function preview(line)
		local theme = M.themes[line]
		if not theme then
			return
		end
		if M.apply(theme.id, false) then
			render(theme.id)
		else
			render(M.current())
		end
	end

	local function goto_line(line)
		local count = vim.api.nvim_buf_line_count(bufnr)
		line = math.max(1, math.min(count, line))
		preview(line)
		if vim.api.nvim_win_is_valid(win) then
			vim.api.nvim_win_set_cursor(win, { line, 0 })
		end
	end

	local function move(delta)
		local count = vim.api.nvim_buf_line_count(bufnr)
		local line = vim.api.nvim_win_get_cursor(win)[1]
		line = ((line - 1 + delta) % count) + 1
		goto_line(line)
	end

	local function choose()
		local line = vim.api.nvim_win_get_cursor(win)[1]
		local theme = M.themes[line]
		if theme then
			picker_confirmed = true
			picker_original = nil
			M.apply(theme.id, true)
		end
		close_picker()
	end

	local function cancel()
		local original = picker_original
		picker_original = nil
		picker_confirmed = false
		close_picker()
		-- Apply after the window is closed so ColorScheme fires normally.
		if original then
			M.apply(original, false)
		end
	end

	local function map(lhs, rhs, desc)
		vim.keymap.set("n", lhs, rhs, {
			buffer = bufnr,
			nowait = true,
			silent = true,
			desc = desc,
		})
	end

	map("<CR>", choose, "Apply theme")
	map("q", cancel, "Close theme picker")
	map("<Esc>", cancel, "Close theme picker")
	map("<C-c>", cancel, "Close theme picker")
	map("j", function() move(1) end, "Preview next theme")
	map("<Down>", function() move(1) end, "Preview next theme")
	map("k", function() move(-1) end, "Preview previous theme")
	map("<Up>", function() move(-1) end, "Preview previous theme")
	map("<C-n>", function() move(1) end, "Preview next theme")
	map("<C-p>", function() move(-1) end, "Preview previous theme")
	map("gg", function() goto_line(1) end, "Preview first theme")
	map("G", function() goto_line(#M.themes) end, "Preview last theme")
end

function M.setup()
	-- Keep the original Rose Pine background override.
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("theme.rose-pine-bg", { clear = true }),
		callback = apply_extra_highlights,
	})
	vim.opt.list = false

	vim.api.nvim_create_user_command("Theme", function(opts)
		if opts.args ~= "" then
			if not M.apply(opts.args, true) then
				vim.notify("Use :Theme to see available themes", vim.log.levels.WARN)
			end
		else
			M.picker()
		end
	end, {
		nargs = "?",
		complete = function()
			return M.ids()
		end,
		desc = "Pick or set the colorscheme",
	})

	-- Let lowercase :theme work too (user commands must start uppercase).
	vim.cmd([[cnoreabbrev <expr> theme (getcmdtype() ==# ':' && getcmdline() ==# 'theme') ? 'Theme' : 'theme']])

	M.restore()
end

return M
