-- LSP Support
return {
  -- https://github.com/neovim/nvim-lspconfig
  'neovim/nvim-lspconfig',
  -- Load before the first FileType so the initial buffer also gets an LSP client.
  event = { 'BufReadPre', 'BufNewFile', 'VeryLazy' },
  dependencies = {
    -- LSP Management
    -- mason.nvim itself is loaded early from plugins/nvim-mason.lua
    -- https://github.com/mason-org/mason-lspconfig.nvim
    { 'williamboman/mason-lspconfig.nvim' },

    -- Useful status updates for LSP
    -- https://github.com/j-hui/fidget.nvim
    { 'j-hui/fidget.nvim', opts = {} },
  },
  config = function()
    -- mason.nvim is set up early in plugins/nvim-mason.lua
    require('mason-lspconfig').setup({
      -- ruff is installed through Mason as a formatter/linter; nvim-lint already
      -- runs it, so don't also enable its LSP (that would duplicate diagnostics).
      automatic_enable = { exclude = { 'ruff' } },
      -- Install these LSPs automatically
      ensure_installed = {
        'bashls',
        'clangd', -- C / C++
        'cssls',
        'html',
        'lua_ls',
        'jsonls',
        'lemminx',
        'marksman',
        'pyright', -- Python
        'yamlls',
        -- asm-lsp is intentionally not listed: Mason builds it from source
        -- with cargo, so its prebuilt binary is installed manually instead.
      },
    })

    -- Use Neovim's built-in capabilities (no nvim-cmp installed).
    vim.lsp.config('*', {
      capabilities = vim.lsp.protocol.make_client_capabilities(),
    })

    -- Built-in completion for every attached server. This is done on LspAttach
    -- instead of in the shared on_attach so server-specific handlers (clangd
    -- has one) are not overwritten.
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('lsp.completion', { clear = true }),
      callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if not client then
          return
        end

        local provider = client.server_capabilities.completionProvider
        if provider then
          -- autotrigger only fires on the server's trigger characters by
          -- default. Add word characters so suggestions also pop up while
          -- typing plain identifiers.
          provider.triggerCharacters = provider.triggerCharacters or {}
          for ch in ('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_'):gmatch('.') do
            if not vim.tbl_contains(provider.triggerCharacters, ch) then
              table.insert(provider.triggerCharacters, ch)
            end
          end
        end

        -- Complete as you type; <C-Space> still works for a manual trigger.
        vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
      end,
    })

    -- C / C++ (clangd). The default root markers already pick up
    -- compile_commands.json / compile_flags.txt when a project has one.
    vim.lsp.config('clangd', {
      cmd = { 'clangd', '--background-index' },
    })

    -- Python (pyright). Deep-merged with lspconfig's defaults.
    vim.lsp.config('pyright', {
      settings = {
        python = {
          analysis = {
            typeCheckingMode = 'basic',
            autoSearchPaths = true,
            useLibraryCodeForTypes = true,
          },
        },
      },
    })

    -- Assembly (asm-lsp: NASM / GAS / Go asm). Neovim maps .s/.S/.asm to the
    -- 'asm' filetype and .nasm to 'nasm', so both are included here.
    -- The prebuilt v0.9.0 binary is used because v0.10.x needs glibc >= 2.39.
    local asm_lsp_bin = vim.fn.stdpath('data') .. '/lsp-servers/asm-lsp'
    vim.lsp.config('asm_lsp', {
      cmd = { vim.fn.executable(asm_lsp_bin) == 1 and asm_lsp_bin or 'asm-lsp' },
      filetypes = { 'asm', 'nasm', 'gas', 'vmasm' },
    })
    -- Not installed through Mason, so enable it explicitly.
    vim.lsp.enable('asm_lsp')

    -- Lua LSP settings (replaces the deprecated neodev.nvim)
    vim.lsp.config('lua_ls', {
      settings = {
        Lua = {
          diagnostics = {
            -- Get the language server to recognize the `vim` global
            globals = { 'vim' },
          },
          workspace = {
            library = vim.api.nvim_get_runtime_file('', true),
            checkThirdParty = false,
          },
          telemetry = { enable = false },
        },
      },
    })

    -- Globally configure all LSP floating preview popups (like hover, signature help, etc)
    local open_floating_preview = vim.lsp.util.open_floating_preview
    function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
      opts = opts or {}
      opts.border = opts.border or 'rounded' -- Set border to rounded
      return open_floating_preview(contents, syntax, opts, ...)
    end
  end,
}
