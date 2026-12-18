local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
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

require("vim-options")
require("keymaps") -- sets mapleader, so it must run before lazy loads plugin keymaps
require("autocmds")
require("lazy").setup("plugins", {
	change_detection = {
		notify = false,
	},
	rocks = {
		enabled = false, -- no plugin here needs luarocks
	},
})
