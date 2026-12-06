# neovim config

A modular Neovim configuration built on [lazy.nvim](https://github.com/folke/lazy.nvim)
(not the LazyVim distro). Each plugin is defined in its own file under `lua/plugins/`.

## Structure

```
init.lua                 entry point: bootstrap lazy.nvim, :Run command, load core modules
lua/core/options.lua     editor options (vim.opt)
lua/core/keymaps.lua     all keymaps, grouped by prefix
lua/plugins/*.lua        one lazy.nvim plugin spec per file
lazy-lock.json           pinned plugin versions
```

## Plugins

- [nvim-autopairs](https://github.com/windwp/nvim-autopairs)
- [bigfile.nvim](https://github.com/LunarVim/bigfile.nvim)
- [tokyonight.nvim](https://github.com/folke/tokyonight.nvim) / [rose-pine](https://github.com/rose-pine/neovim)
- [catppuccin](https://github.com/catppuccin/nvim), [kanagawa](https://github.com/rebelot/kanagawa.nvim), [gruvbox](https://github.com/ellisonleao/gruvbox.nvim), [everforest](https://github.com/sainnhe/everforest), [nightfox](https://github.com/EdenEast/nightfox.nvim), [cyberdream](https://github.com/scottmckendry/cyberdream.nvim), [poimandres](https://github.com/olivercederborg/poimandres.nvim), [onedark](https://github.com/navarasu/onedark.nvim), [dracula](https://github.com/Mofiqul/dracula.nvim), [bamboo](https://github.com/ribru17/bamboo.nvim), [lackluster](https://github.com/slugbyte/lackluster.nvim)
- [vim-commentary](https://github.com/tpope/vim-commentary)
- [vim-fugitive](https://github.com/tpope/vim-fugitive)
- [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim)
- [harpoon](https://github.com/ThePrimeagen/harpoon)
- [mason.nvim](https://github.com/williamboman/mason.nvim) + [mason-lspconfig.nvim](https://github.com/mason-org/mason-lspconfig.nvim) + [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)
- [fidget.nvim](https://github.com/j-hui/fidget.nvim)
- [conform.nvim](https://github.com/stevearc/conform.nvim) + [mason-conform.nvim](https://github.com/zapling/mason-conform.nvim)
- [nvim-lint](https://github.com/mfussenegger/nvim-lint) + [mason-nvim-lint](https://github.com/rshkarin/mason-nvim-lint)
- [quickfixdd](https://github.com/TamaMcGlinn/quickfixdd)
- [nvim-surround](https://github.com/kylechui/nvim-surround)
- [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) (+ fzf-native, ui-select)
- [trouble.nvim](https://github.com/folke/trouble.nvim)
- [which-key.nvim](https://github.com/folke/which-key.nvim)
- [neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim)
- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) (main branch / Neovim 0.12+)
- [nvim-treesitter-textobjects](https://github.com/nvim-treesitter/nvim-treesitter-textobjects)
- [asm-lsp](https://github.com/bergercookie/asm-lsp) (prebuilt v0.9.0 binary at `~/.local/share/nvim/lsp-servers/asm-lsp`; newer releases require glibc >= 2.39)

## LSP / completion

clangd (C/C++), pyright (Python), lua_ls and the other servers are installed by Mason.
Completion is Neovim's built-in LSP completion (no nvim-cmp): it pops up as you type,
`<C-y>` accepts, and `<C-Space>` forces a manual trigger.

## Themes

Type `:theme` (or `:Theme`) to open a small floating picker. Moving with `j`/`k`
previews each theme live, `<CR>` keeps it, and `q`/`<Esc>` cancels and restores the
previous theme. `:Theme <name>` applies directly.

The selection is saved to `~/.local/state/nvim/theme` and restored on the next
start. With no saved selection the default is Rose Pine. Available themes include
Rose Pine (main/moon/dawn), Tokyo Night (storm/night), Catppuccin (mocha/macchiato),
Kanagawa (wave/dragon), Gruvbox, Everforest, Nightfox, Nordfox, Cyberdream,
Poimandres, One Dark, Dracula, Bamboo, and Lackluster.

## Formatting / linting

Formatting is handled by conform.nvim and is manual by default (`<leader>lf`).
Formatters installed through Mason: `clang-format`, `ruff`, `stylua`, `shfmt`.
Linting runs on buffer enter/write/insert-leave via nvim-lint (`ruff`, `shellcheck`).
Set `format_on_save` in `lua/plugins/nvim-conform.lua` if you want format-on-save.

## Telescope tools

Telescope uses `ripgrep` and `fd`. Mason does not provide them, so prebuilt
binaries are installed in `~/.local/share/nvim/tools/bin` and prepended to
`PATH` by `init.lua`. Replace or update them there if needed.

## Treesitter

The `main` branch requires the `tree-sitter` CLI (installed through Mason). Parsers
are not installed automatically. Install the ones you need once:

```
:TSInstall c cpp python lua asm nasm bash json yaml markdown
```

## Keymap prefixes

Leader key is `Space`.

- `<leader>?` — which-key: show buffer-local keymaps
- `<leader>a` — AI / Copilot
- `<leader>f` — Telescope finders
- `<leader>g` — Git / Fugitive
- `<leader>gh` — Git hunks (gitsigns); `]h` / `[h` navigate hunks
- `<leader>h` — Harpoon
- `<leader>l` — LSP
- `<leader>lf` — format buffer/selection (conform.nvim)
- `<leader>p` — Telescope pickers
- `<leader>q` — quickfix
- `<leader>r` — run current file (C/C++/asm included; opens a terminal split)
- `<leader>s` — window splits
- `<leader>x` — diagnostics / symbols / quickfix via Trouble
- Treesitter text objects: `af`/`if` function, `ac`/`ic` class, `aa`/`ia` parameter;
  `]f`/`[f` next/previous function, `]c`/`[c` next/previous class
