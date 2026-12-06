-- Code Tree Support / Syntax Highlighting
return {
  -- https://github.com/nvim-treesitter/nvim-treesitter
  -- NOTE: the `main` branch is a full rewrite (requires Neovim 0.12).
  -- It does not support lazy-loading and uses `require('nvim-treesitter')`.
  'nvim-treesitter/nvim-treesitter',
  lazy = false,
  build = ':TSUpdate',
  dependencies = {
    -- https://github.com/nvim-treesitter/nvim-treesitter-textobjects
    'nvim-treesitter/nvim-treesitter-textobjects',
  },
  config = function()
    require('nvim-treesitter').setup()

    -- Install parsers once with:
    --   :TSInstall c cpp python lua asm nasm bash json yaml markdown
    -- (the main branch needs the `tree-sitter` CLI; Mason installs it)

    -- Syntax-aware text objects and motions (the dependency was previously unused)
    require('nvim-treesitter-textobjects').setup({
      select = { lookahead = true },
      move = { set_jumps = true },
    })

    local ts_select = require('nvim-treesitter-textobjects.select')
    local ts_move = require('nvim-treesitter-textobjects.move')

    local function select(query)
      return function()
        ts_select.select_textobject(query, 'textobjects')
      end
    end

    local function goto_next_start(query)
      return function()
        ts_move.goto_next_start(query, 'textobjects')
      end
    end

    local function goto_next_end(query)
      return function()
        ts_move.goto_next_end(query, 'textobjects')
      end
    end

    local function goto_previous_start(query)
      return function()
        ts_move.goto_previous_start(query, 'textobjects')
      end
    end

    local function goto_previous_end(query)
      return function()
        ts_move.goto_previous_end(query, 'textobjects')
      end
    end

    -- Select (visual + operator pending)
    vim.keymap.set({ 'x', 'o' }, 'af', select('@function.outer'), { desc = 'Select function' })
    vim.keymap.set({ 'x', 'o' }, 'if', select('@function.inner'), { desc = 'Select inner function' })
    vim.keymap.set({ 'x', 'o' }, 'ac', select('@class.outer'), { desc = 'Select class' })
    vim.keymap.set({ 'x', 'o' }, 'ic', select('@class.inner'), { desc = 'Select inner class' })
    vim.keymap.set({ 'x', 'o' }, 'aa', select('@parameter.outer'), { desc = 'Select parameter' })
    vim.keymap.set({ 'x', 'o' }, 'ia', select('@parameter.inner'), { desc = 'Select inner parameter' })

    -- Jump between functions/classes
    vim.keymap.set({ 'n', 'x', 'o' }, ']f', goto_next_start('@function.outer'), { desc = 'Next function' })
    vim.keymap.set({ 'n', 'x', 'o' }, '[f', goto_previous_start('@function.outer'), { desc = 'Previous function' })
    vim.keymap.set({ 'n', 'x', 'o' }, ']F', goto_next_end('@function.outer'), { desc = 'Next function end' })
    vim.keymap.set({ 'n', 'x', 'o' }, '[F', goto_previous_end('@function.outer'), { desc = 'Previous function end' })
    vim.keymap.set({ 'n', 'x', 'o' }, ']c', goto_next_start('@class.outer'), { desc = 'Next class' })
    vim.keymap.set({ 'n', 'x', 'o' }, '[c', goto_previous_start('@class.outer'), { desc = 'Previous class' })
    vim.keymap.set({ 'n', 'x', 'o' }, ']C', goto_next_end('@class.outer'), { desc = 'Next class end' })
    vim.keymap.set({ 'n', 'x', 'o' }, '[C', goto_previous_end('@class.outer'), { desc = 'Previous class end' })

    -- The rewrite no longer enables highlighting/folding/indent automatically.
    -- Enable them per buffer when a parser is available.
    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter.start', { clear = true }),
      callback = function()
        if vim.bo.filetype == '' then
          return
        end

        -- Silent for filetypes without an installed parser
        if not pcall(vim.treesitter.start) then
          return
        end

        vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
        vim.wo.foldmethod = 'expr'
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end,
    })
  end,
}
