-- folke/snacks.nvim: a collection of small QoL modules. Only the ones enabled below are active.
--   input    -> vim.ui.input UI (replaces the archived dressing.nvim; vim.ui.select stays on telescope-ui-select)
--   notifier -> vim.notify popups + history
--   bigfile  -> disables heavy features (treesitter, LSP, ...) on huge files
--   indent   -> indent guides + current scope (replaces indent-blankline)
--   lazygit  -> lazygit in a floating terminal, themed to the colorscheme
return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	---@type snacks.Config
	opts = {
		input = { enabled = true },
		notifier = { enabled = true },
		bigfile = { enabled = true },
		indent = {
			enabled = true,
			indent = { char = "┊" },
		},
		lazygit = { enabled = true },
	},
	keys = {
		{
			"<leader>G",
			function()
				Snacks.lazygit()
			end,
			desc = "Lazygit",
		},
		{
			"<leader>N",
			function()
				Snacks.notifier.show_history()
			end,
			desc = "Notification history",
		},
	},
}
