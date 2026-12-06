-- Set leader key to space
vim.g.mapleader = " "

local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Start/end lines of the current visual selection (sorted)
local function visual_range()
  local start, finish = vim.fn.line("v"), vim.fn.line(".")
  return { math.min(start, finish), math.max(start, finish) }
end

-- General
map("n", "<leader>pv", "<cmd>Neotree toggle<CR>", { desc = "Toggle file explorer" })
map("n", "<leader>r", ":Run<CR>", { desc = "Run current file" })
map("n", "<leader>wq", ":wq<CR>", { desc = "Save and quit" })
map("n", "<leader>qq", ":q!<CR>", { desc = "Quit without saving" })
map("n", "<leader>ww", ":w<CR>", { desc = "Save" })
map("n", "<leader>?", function()
  require("which-key").show({ global = false })
end, { desc = "Buffer local keymaps" })
map("n", "gx", function()
  vim.ui.open(vim.fn.expand("<cfile>"))
end, { desc = "Open URL/file under cursor" })

-- Move selected lines up/down
vim.api.nvim_set_keymap("v", "<S-K>", ":m '<-2<CR>gv=gv", { noremap = true, silent = true })
vim.api.nvim_set_keymap("v", "<S-J>", ":m '>+1<CR>gv=gv", { noremap = true, silent = true })

-- Git / Fugitive (<leader>g)
map("n", "<leader>gs", "<cmd>Git<CR>", { desc = "Git status" })
map("n", "<leader>gc", function()
  vim.ui.input({ prompt = "Commit message: " }, function(msg)
    if msg and #msg > 0 then
      vim.cmd("Git commit -m '" .. msg:gsub("'", [["]]) .. "'")
    else
      vim.notify("Commit canceled (empty message)", vim.log.levels.WARN)
    end
  end)
end, { desc = "Git commit with message" })
map("n", "<leader>ga", "<cmd>Git add .<CR>", { desc = "Git add" })
map("n", "<leader>gp", "<cmd>Git push<CR>", { desc = "Git push" })
map("n", "<leader>gP", "<cmd>Git pull<CR>", { desc = "Git pull" })
map("n", "<leader>gd", "<cmd>Gdiffsplit<CR>", { desc = "Git diff split" })
map("n", "<leader>gb", "<cmd>Git blame<CR>", { desc = "Git blame" })
map("n", "<leader>gB", "<cmd>GitBlameToggle<CR>", { desc = "Toggle git blame" })

-- Git hunks / gitsigns (<leader>gh)
map("n", "]h", function()
  require("gitsigns").next_hunk()
end, { desc = "Next git hunk" })
map("n", "[h", function()
  require("gitsigns").prev_hunk()
end, { desc = "Previous git hunk" })
map("n", "<leader>ghs", function()
  require("gitsigns").stage_hunk()
end, { desc = "Stage hunk" })
map("v", "<leader>ghs", function()
  require("gitsigns").stage_hunk(visual_range())
end, { desc = "Stage selection" })
map("n", "<leader>ghr", function()
  require("gitsigns").reset_hunk()
end, { desc = "Reset hunk" })
map("v", "<leader>ghr", function()
  require("gitsigns").reset_hunk(visual_range())
end, { desc = "Reset selection" })
map("n", "<leader>ghu", function()
  require("gitsigns").undo_stage_hunk()
end, { desc = "Undo stage hunk" })
map("n", "<leader>ghp", function()
  require("gitsigns").preview_hunk()
end, { desc = "Preview hunk" })
map("n", "<leader>ghb", function()
  require("gitsigns").blame_line({ full = true })
end, { desc = "Blame line" })
map("n", "<leader>ght", function()
  require("gitsigns").toggle_current_line_blame()
end, { desc = "Toggle line blame" })
map("n", "<leader>ghd", function()
  require("gitsigns").diffthis()
end, { desc = "Diff this" })
map("n", "<leader>ghD", function()
  require("gitsigns").diffthis("~")
end, { desc = "Diff this against HEAD" })

-- Split window management (<leader>s)
map("n", "<leader>sv", "<C-w>v", { desc = "Split vertically" })
map("n", "<leader>sh", "<C-w>s", { desc = "Split horizontally" })
map("n", "<leader>se", "<C-w>=", { desc = "Make splits equal" })
map("n", "<leader>sx", ":close<CR>", { desc = "Close split" })
map("n", "<leader>sj", "<C-w>-", { desc = "Decrease height" })
map("n", "<leader>sk", "<C-w>+", { desc = "Increase height" })
map("n", "<leader>sl", "<C-w>5>", { desc = "Increase width" })
map("n", "<leader>sL", "<C-w>5<", { desc = "Decrease width" })

-- Quickfix (<leader>q)
map("n", "<leader>qo", ":copen<CR>", { desc = "Open quickfix" })
map("n", "<leader>qf", ":cfirst<CR>", { desc = "First quickfix item" })
map("n", "<leader>qn", ":cnext<CR>", { desc = "Next quickfix item" })
map("n", "<leader>qp", ":cprev<CR>", { desc = "Previous quickfix item" })
map("n", "<leader>ql", ":clast<CR>", { desc = "Last quickfix item" })
map("n", "<leader>qc", ":cclose<CR>", { desc = "Close quickfix" })

-- Telescope (<leader>p / <leader>f)
-- Wrap every picker in a function so Telescope stays lazy-loaded.
local function telescope(picker)
  return function()
    require("telescope.builtin")[picker]()
  end
end

map("n", "<leader>pf", telescope("find_files"), { desc = "Find files" })
map("n", "<leader>pr", telescope("live_grep"), { desc = "Live grep" })
map("n", "<leader>pe", telescope("help_tags"), { desc = "Search help tags" })
map("n", "<leader>pd", telescope("current_buffer_fuzzy_find"), { desc = "Fuzzy find in buffer" })
map("n", "<leader>pw", telescope("lsp_document_symbols"), { desc = "LSP document symbols" })
map("n", "<leader>px", telescope("lsp_incoming_calls"), { desc = "LSP incoming calls" })
map("n", "<leader>fm", function()
  require("telescope.builtin").treesitter({ symbols = { "function", "method" } })
end, { desc = "Find functions/methods with Treesitter" })

-- Live grep inside the directory under the cursor in neo-tree
map("n", "<leader>ft", function()
  local ok, state = pcall(function()
    return require("neo-tree.sources.manager").get_state("filesystem")
  end)
  if not ok or not state or not state.tree then
    return
  end
  local node = state.tree:get_node()
  if not node then
    return
  end
  local path = node:get_id()
  if node.type ~= "directory" then
    path = vim.fn.fnamemodify(path, ":h")
  end
  require("telescope.builtin").live_grep({ search_dirs = { path } })
end, { desc = "Live grep in neo-tree node" })

-- Diagnostics / lists (trouble) (<leader>x)
map("n", "<leader>xx", function()
  require("trouble").toggle("diagnostics")
end, { desc = "Toggle diagnostics" })
map("n", "<leader>xX", function()
  require("trouble").toggle("diagnostics", { filter = { buf = 0 } })
end, { desc = "Toggle buffer diagnostics" })
map("n", "<leader>xs", function()
  require("trouble").toggle("symbols")
end, { desc = "Toggle symbols" })
map("n", "<leader>xl", function()
  require("trouble").toggle("lsp")
end, { desc = "Toggle LSP references" })
map("n", "<leader>xq", function()
  require("trouble").toggle("qflist")
end, { desc = "Toggle quickfix" })
map("n", "<leader>xL", function()
  require("trouble").toggle("loclist")
end, { desc = "Toggle location list" })

-- AI / Copilot (<leader>a)
-- Ghost text is accepted with Alt+L (configured in plugins/nvim-copilot.lua)
map("n", "<leader>ai", "<cmd>Copilot toggle<CR>", { desc = "Toggle Copilot" })
map("n", "<leader>as", "<cmd>Copilot status<CR>", { desc = "Copilot status" })
map("n", "<leader>ap", "<cmd>Copilot panel<CR>", { desc = "Open Copilot panel" })

-- Harpoon (<leader>h)
map("n", "<leader>ha", function()
  require("harpoon.mark").add_file()
end, { desc = "Add file to harpoon" })
map("n", "<leader>hh", function()
  require("harpoon.ui").toggle_quick_menu()
end, { desc = "Toggle harpoon menu" })
for i = 1, 9 do
  map("n", "<leader>h" .. i, function()
    require("harpoon.ui").nav_file(i)
  end, { desc = "Go to harpoon file " .. i })
end

-- LSP (<leader>l) -- kept separate from <leader>g (Git) to avoid conflicts
map("n", "<leader>lh", vim.lsp.buf.hover, { desc = "Hover" })
map("n", "<leader>ld", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "<leader>lD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
map("n", "<leader>li", vim.lsp.buf.implementation, { desc = "Go to implementation" })
map("n", "<leader>lt", vim.lsp.buf.type_definition, { desc = "Go to type definition" })
map("n", "<leader>lr", vim.lsp.buf.references, { desc = "Find references" })
map("n", "<leader>lS", vim.lsp.buf.signature_help, { desc = "Signature help" })
map("n", "<leader>lR", vim.lsp.buf.rename, { desc = "Rename symbol" })

-- Formatting uses conform.nvim, with LSP formatting as a fallback.
-- In visual mode conform detects the selection itself, so no range is passed.
local function format()
  require("conform").format({
    async = true,
    lsp_format = "fallback",
  })
end

map({ "n", "v" }, "<leader>lf", format, { desc = "Format buffer/selection" })

map("n", "<leader>la", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "<leader>le", vim.diagnostic.open_float, { desc = "Show diagnostic" })
map("n", "<leader>lp", vim.diagnostic.goto_prev, { desc = "Previous diagnostic" })
map("n", "<leader>ln", vim.diagnostic.goto_next, { desc = "Next diagnostic" })
map("n", "<leader>ls", vim.lsp.buf.document_symbol, { desc = "Document symbols" })

-- Built-in LSP completion autotriggers from the LspAttach handler in
-- plugins/nvim-lspconfig.lua. This is the manual trigger.
map("i", "<C-Space>", "<C-x><C-o>", { desc = "Trigger LSP completion" })
