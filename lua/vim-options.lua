-- Indentation (vim-sleuth overrides these per file when it detects the file's style)
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.autoindent = true
vim.opt.smartindent = true

vim.opt.clipboard = "unnamedplus"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.wrap = true
vim.opt.linebreak = true -- Companion to wrap, don't split words
vim.opt.breakindent = true -- Wrapped lines keep their indentation

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.termguicolors = true
vim.opt.background = "dark"
vim.opt.signcolumn = "yes" -- Always show, so diagnostics/git signs don't shift text

vim.opt.backspace = "indent,eol,start"

vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.splitkeep = "cursor"

vim.opt.cmdheight = 1
vim.opt.showmode = false -- lualine shows the mode
vim.opt.undofile = true
vim.opt.cursorline = true
vim.opt.mouse = "a"

vim.opt.pumheight = 10 -- Popup menu height
vim.opt.fileencoding = "utf-8"
