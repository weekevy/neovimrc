-- Bootstrap lazy
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Extra CLI tools used by Telescope (ripgrep, fd). Mason no longer ships
-- ripgrep/fd, so they live in the Neovim data directory.
local tools_bin = vim.fn.stdpath("data") .. "/tools/bin"
if vim.fn.isdirectory(tools_bin) == 1 then
  vim.env.PATH = tools_bin .. ":" .. vim.env.PATH
end

-- This has to be set before initializing lazy
vim.g.mapleader = " "
require("lazy").setup("plugins", {
   change_detection = {
    enabled = true, -- automatically check for config file changes and reload the ui
    notify = false, -- turn off notifications whenever plugin changes are made
  },
})


vim.api.nvim_create_user_command("Run", function()
  local ft = vim.bo.filetype
  local path = vim.fn.expand("%:p")
  if path == "" or vim.bo.modified then
    vim.notify("Run: save the buffer first", vim.log.levels.WARN)
    return
  end

  local file = vim.fn.shellescape(path)
  local ext = vim.fn.expand("%:e")
  local lext = ext:lower()
  local cmd

  -- Pick the first available executable so :Run works across machines
  local function first_available(...)
    for _, exe in ipairs({ ... }) do
      if vim.fn.executable(exe) == 1 then
        return exe
      end
    end
  end

  -- Compiled binaries go in the Neovim cache dir (some systems mount /tmp noexec)
  local outdir = vim.fn.stdpath("cache") .. "/run"
  vim.fn.mkdir(outdir, "p")
  local out = outdir .. "/" .. vim.fn.fnamemodify(path, ":t:r") .. "_" .. vim.fn.getpid()
  local out_q = vim.fn.shellescape(out)

  if ft == "python" then
    cmd = (first_available("python3", "python") or "python3") .. " " .. file
  elseif ft == "javascript" then
    cmd = (first_available("node") or "node") .. " " .. file
  elseif ft == "typescript" then
    if vim.fn.executable("ts-node") == 1 then
      cmd = "ts-node " .. file
    elseif vim.fn.executable("npx") == 1 then
      cmd = "npx ts-node " .. file
    else
      cmd = "ts-node " .. file
    end
  elseif ft == "lua" then
    cmd = (first_available("lua", "luajit", "lua5.4") or "lua") .. " " .. file
  elseif ft == "sh" then
    cmd = (first_available("bash", "sh") or "bash") .. " " .. file
  elseif ft == "ruby" then
    cmd = (first_available("ruby") or "ruby") .. " " .. file
  elseif ft == "c" then
    local cc = first_available("gcc", "clang") or "gcc"
    cmd = ("%s -Wall -Wextra -g %s -o %s && %s"):format(cc, file, out_q, out_q)
  elseif ft == "cpp" then
    local cxx = first_available("g++", "clang++") or "g++"
    cmd = ("%s -std=c++17 -Wall -Wextra -g %s -o %s && %s"):format(cxx, file, out_q, out_q)
  elseif ft == "asm" or ft == "nasm" then
    local obj = vim.fn.shellescape(out .. ".o")
    local ld = first_available("ld") or "ld"
    local cc = first_available("gcc", "clang") or "gcc"

    -- A file defining `main` links against libc; a bare `_start` program does not.
    local has_main = false
    for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
      if line:find("%f[%w_]main%f[%W]") then
        has_main = true
        break
      end
    end
    local linker = has_main and (cc .. " -no-pie %s -o %s"):format(obj, out_q)
      or ("%s %s -o %s"):format(ld, obj, out_q)

    if lext == "asm" or lext == "nasm" then
      -- NASM syntax (.asm / .nasm)
      local asm = first_available("nasm") or "nasm"
      cmd = ("%s -f elf64 %s -o %s && %s && %s"):format(asm, file, obj, linker, out_q)
    elseif ext == "S" then
      -- Preprocessed GAS syntax (.S): gcc handles the C preprocessor
      if has_main then
        cmd = ("%s -no-pie %s -o %s && %s"):format(cc, file, out_q, out_q)
      else
        cmd = ("%s -c %s -o %s && %s && %s"):format(cc, file, obj, linker, out_q)
      end
    elseif lext == "s" then
      -- GAS syntax (.s)
      if has_main then
        cmd = ("%s -no-pie %s -o %s && %s"):format(cc, file, out_q, out_q)
      else
        cmd = ("%s %s -o %s && %s && %s"):format(
          first_available("as") or "as", file, obj, linker, out_q)
      end
    else
      cmd = ("%s -c %s -o %s && %s && %s"):format(cc, file, obj, linker, out_q)
    end
  else
    vim.notify("No run command defined for filetype: " .. ft, vim.log.levels.WARN)
    return
  end

  -- Run in a terminal split instead of blocking Neovim with :!
  vim.cmd("botright 12split")
  vim.cmd("terminal " .. cmd)
end, {})


-- These modules are not loaded by lazy
require("core.options")
require("core.keymaps")
require("core.theme").setup()
require("core.tmux").setup()
