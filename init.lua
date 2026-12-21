-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end

local function find_file_under_cursor()
  local filename = vim.fn.expand('<cfile>')
  require('telescope.builtin').find_files({
    default_text = filename
  })
end

vim.opt.rtp:prepend(lazypath)
vim.opt.termguicolors = true

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.loadad_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Load active Omarchy theme (filtering out the LazyVim selector spec)
local omarchy_current_dir = vim.fn.expand("~/.local/state/omarchy/current")
local omarchy_theme_file = omarchy_current_dir .. "/theme/neovim.lua"

local function read_file(path)
  local f = io.open(path, "r")
  if not f then return nil end
  local content = f:read("*a")
  f:close()
  return content
end

local function load_omarchy_theme(path)
  local specs = {}
  local colorscheme = nil
  local ok_theme, loaded_theme = pcall(dofile, path)
  if ok_theme and type(loaded_theme) == "table" then
    for _, entry in ipairs(loaded_theme) do
      if entry[1] == "LazyVim/LazyVim" then
        if entry.opts and entry.opts.colorscheme then
          colorscheme = entry.opts.colorscheme
        end
      else
        entry.lazy = false
        entry.priority = entry.priority or 1000
        table.insert(specs, entry)
      end
    end
  end
  return specs, colorscheme
end

local omarchy_theme_specs, omarchy_colorscheme = load_omarchy_theme(omarchy_theme_file)
omarchy_colorscheme = omarchy_colorscheme or "tokyonight-night"
local omarchy_last_theme_content = read_file(omarchy_theme_file)

if #omarchy_theme_specs == 0 then
  omarchy_theme_specs = {
    {
      "folke/tokyonight.nvim",
      lazy = false,
      priority = 1000,
    },
  }
end

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    omarchy_theme_specs,

    {'williamboman/mason.nvim'},
    {'williamboman/mason-lspconfig.nvim'},
    {'sindrets/diffview.nvim'}, 
    {'vgaspary/jjdiff.nvim'},
    {
      'neovim/nvim-lspconfig',
      lazy = false,
    },
    {
      "nvim-tree/nvim-tree.lua",
      version = "*",
      lazy = false,
      dependencies = {
        "nvim-tree/nvim-web-devicons",
      },
      config = function()
        require("nvim-tree").setup {
          git = {
            ignore = false,
          }
        }
      end,
    },
    {
      "nvim-telescope/telescope.nvim",
      tag = '0.1.8',
      dependencies = {
        "nvim-lua/plenary.nvim"
      },
      config = function()
        require("telescope").setup({
          defaults = {
            hidden = true,
            no_ignore = true,
          }
        })
      end,
    },
    {
      "nvimtools/hydra.nvim",
      config = function()
        local Hydra = require("hydra")

        Hydra({
          name = "Window Resize",
          mode = "n",
          body = "<C-w>r",
          heads = {
            { "j", "5<C-w>+" },
            { "k", "5<C-w>-" },
            { "h", "5<C-w><" },
            { "l", "5<C-w>>" },
            { "<Esc>", nil, { exit = true } },
            { "<CR>", nil, { exit = true } },
          }
        })
      end
    },
    {
      "OXY2DEV/markview.nvim",
      lazy = false,
    },
    {
      "3rd/image.nvim",
      build = false, -- so that it doesn't build the rock https://github.com/3rd/image.nvim/issues/91#issuecomment-2453430239
      opts = {
        processor = "magick_cli",
      }
    }
  },

  -- automatically check for plugin updates
  checker = { enabled = true },
})

vim.opt.clipboard = "unnamedplus"
vim.opt.completeopt = { "menu", "menuone", "noselect", "popup" }
vim.opt.expandtab = true
vim.opt.ignorecase = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.tabstop = 2
vim.opt.guicursor = {
  "i-n-v-c-sm:block-Cursor/lCursor",
}

vim.api.nvim_create_autocmd("TermOpen", { pattern = "*", command = "startinsert" })
vim.keymap.set('n', 'j', "gj", { noremap = true })
vim.keymap.set('n', 'k', "gk", { noremap = true })
vim.keymap.set('v', 'p', '"_dP', { noremap = true })
vim.keymap.set('v', '<S-j>', ":m '>+1<cr>gv=gv", { noremap = true })
vim.keymap.set('v', '<S-k>', ":m '<-2<cr>gv=gv", { noremap = true })
vim.keymap.set('t', '<Esc><Esc>', "<C-\\><C-n>", { noremap = true })
vim.keymap.set('n', '<leader>tt', ":botright split | term<cr>", { noremap = true })
vim.keymap.set('n', '<leader>gg', ":botright vsplit | vertical resize 100 | term<cr>agy<cr>", { noremap = true })
vim.keymap.set('n', '<leader>r', "<cmd>.w !bash<cr>", { noremap = true })
vim.keymap.set('n', '<leader>jf', '<cmd>%!jq .<cr>', { noremap = true})
vim.keymap.set('n', '<leader>ff', '<cmd>Telescope find_files<cr>', { noremap = true})
vim.keymap.set('n', '<leader>fg', '<cmd>Telescope live_grep<cr>', { noremap = true})
vim.keymap.set('n', '<leader>mm', '<cmd>Markview<cr>', { noremap = true})
vim.keymap.set('n', '<leader>ms', '<cmd>Markview splitToggle<cr>', { noremap = true})
vim.keymap.set('n', '<leader>gf', find_file_under_cursor, { noremap = true, silent = true })
-- Live grep the visual selection
vim.keymap.set('v', '<leader>fg', function()
  local saved_reg = vim.fn.getreg('v')
  vim.cmd('noau normal! "vy"')
  local text = vim.fn.getreg('v')
  vim.fn.setreg('v', saved_reg)
  text = string.gsub(text, "\n", "")
  require('telescope.builtin').live_grep({ default_text = text })
end, { noremap = true})


if not pcall(vim.cmd.colorscheme, omarchy_colorscheme) then
  pcall(vim.cmd.colorscheme, "tokyonight-night")
end

-- Hot-reload theme when Omarchy switches themes or Aether updates neovim.lua
local uv = vim.uv or vim.loop
local lazy_root = vim.fn.stdpath("data") .. "/lazy"

local function add_lazy_plugin_to_rtp(spec_name, explicit_name)
  local candidates = {}
  if type(explicit_name) == "string" and explicit_name ~= "" then
    table.insert(candidates, explicit_name)
  end
  if type(spec_name) == "string" then
    local repo = spec_name:match("[^/]+$")
    if repo then
      table.insert(candidates, repo)
      local stripped = repo:gsub("%.nvim$", ""):gsub("%-nvim$", "")
      if stripped ~= repo then
        table.insert(candidates, stripped)
      end
    end
  end

  local rtp = vim.opt.rtp:get()
  for _, name in ipairs(candidates) do
    local dir = lazy_root .. "/" .. name
    if uv.fs_stat(dir) then
      if not vim.tbl_contains(rtp, dir) then
        vim.opt.rtp:prepend(dir)
      end
      return
    end
  end
end

local function apply_omarchy_theme(path, force)
  path = path or omarchy_theme_file
  local content = read_file(path)
  if not content or (not force and content == omarchy_last_theme_content) then
    return false
  end

  local specs, colorscheme = load_omarchy_theme(path)
  if not colorscheme then
    return false
  end

  for _, entry in ipairs(specs) do
    if type(entry.dependencies) == "table" then
      for _, dep in ipairs(entry.dependencies) do
        if type(dep) == "string" then
          add_lazy_plugin_to_rtp(dep, nil)
        elseif type(dep) == "table" then
          add_lazy_plugin_to_rtp(dep[1], dep.name)
        end
      end
    end

    add_lazy_plugin_to_rtp(entry[1], entry.name)

    if type(entry.opts) == "table" then
      local repo = type(entry[1]) == "string" and entry[1]:match("[^/]+$") or nil
      local mod_name = entry.main or entry.name or (repo and repo:gsub("%.nvim$", ""):gsub("%-nvim$", ""))
      if mod_name then
        local ok_mod, mod = pcall(require, mod_name)
        if ok_mod and type(mod) == "table" and type(mod.setup) == "function" then
          pcall(mod.setup, entry.opts)
        end
      end
    end
  end

  pcall(vim.cmd, "highlight clear")
  if pcall(vim.cmd.colorscheme, colorscheme) then
    omarchy_last_theme_content = content
    vim.cmd("redraw!")
    return true
  end
  return false
end

if uv.fs_stat(omarchy_current_dir) then
  local watcher = uv.new_fs_event()
  local debounce = uv.new_timer()
  local function schedule_reload()
    if not debounce or debounce:is_closing() then return end
    debounce:stop()
    debounce:start(150, 0, vim.schedule_wrap(function()
      apply_omarchy_theme(omarchy_theme_file, false)
    end))
  end

  if watcher then
    watcher:start(omarchy_current_dir, {}, function(err, filename)
      if err then return end
      if not filename or filename == "theme" or filename == "theme.generation" or filename == "theme.name" then
        schedule_reload()
      end
    end)
  end

  -- Also react to aether.nvim's in-place neovim.lua change notifications
  vim.api.nvim_create_autocmd("User", {
    pattern = "LazyReload",
    callback = schedule_reload,
  })

  -- Keep handles rooted against GC and close cleanly on exit
  _G._omarchy_theme_reload = {
    watcher = watcher,
    debounce = debounce,
    apply = apply_omarchy_theme,
  }

  vim.api.nvim_create_autocmd("VimLeavePre", {
    callback = function()
      if debounce and not debounce:is_closing() then
        debounce:stop()
        debounce:close()
      end
      if watcher and not watcher:is_closing() then
        watcher:stop()
        watcher:close()
      end
    end,
  })
end

-----------------------
----- LSP stuff -------
-----------------------

-- Guard against LSP servers returning JSON null (vim.NIL userdata) for sortText/label
local function completion_sort_key(entry)
  local item = vim.tbl_get(entry, 'user_data', 'nvim', 'lsp', 'completion_item')
  if type(item) == 'table' then
    if type(item.sortText) == 'string' then
      return item.sortText
    end
    if type(item.label) == 'string' then
      return item.label
    end
  end
  return type(entry.word) == 'string' and entry.word or ''
end

-- Attach keybindings when an LSP server attaches to a buffer
vim.api.nvim_create_autocmd('LspAttach', {
  desc = 'LSP keybindings',
  callback = function(event)
    local opts = { buffer = event.buf }

    vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
    vim.keymap.set('n', 'go', vim.lsp.buf.type_definition, opts)
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
    vim.keymap.set('n', 'gs', vim.lsp.buf.signature_help, opts)
    vim.keymap.set('n', '<F2>', vim.lsp.buf.rename, opts)
    vim.keymap.set('n', '<leader>f', function() vim.lsp.buf.format({ async = true }) end, opts)
    vim.keymap.set('n', '<F4>', vim.lsp.buf.code_action, opts)
    vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, opts)

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, event.buf, {
        autotrigger = true,
        cmp = function(a, b)
          return completion_sort_key(a) < completion_sort_key(b)
        end,
      })
      vim.keymap.set('i', '<C-Space>', function()
        vim.lsp.completion.get()
      end, opts)
    end
  end,
})

require('mason').setup({})
require('mason-lspconfig').setup({})

-- Server specific configurations
vim.lsp.config('clangd', {
  cmd = {
    "clangd",
    "--extra-arg=-std=c++26",
    "--extra-arg=-stdlib=libc++",
  },
})
vim.lsp.enable('clangd')

-- Filetype detection & LSP config for Roc language
vim.filetype.add({
  extension = {
    roc = "roc",
  },
})

vim.lsp.config('roc_ls', {
  cmd = { "roc", "experimental-lsp" },
  filetypes = { "roc" },
})
vim.lsp.enable('roc_ls')
-----------------------
-----------------------
-----------------------
