return {
	"nvim-treesitter/nvim-treesitter",
	-- Pinned: the default branch is now `main`, a rewrite without `nvim-treesitter.configs`.
	-- This config uses the (archived) master API; migrate before switching branches.
	branch = "master",
	event = { "BufReadPre", "BufNewFile" },
	build = ":TSUpdate",
	config = function()
		-- import nvim-treesitter plugin
		local treesitter = require("nvim-treesitter.configs")

		-- configure treesitter
		treesitter.setup({ -- enable syntax highlighting
			highlight = {
				enable = true,
			},
			-- enable indentation
			indent = { enable = true },
			-- ensure these language parsers are installed
			ensure_installed = {
				"bash",
				"c",
				"cpp",
				"css",
				"dockerfile",
				"graphql",
				"go",
				"html",
				"http",
				"javascript",
				"json",
				"lua",
				"markdown",
				"markdown_inline",
				"prisma",
				"python",
				"query",
				"regex",
				"svelte",
				"sql",
				"typescript",
				"tsx",
				"vim",
				"vimdoc",
				"yaml",
				"gitignore",
				"cmake",
			},
			incremental_selection = {
				enable = true,
				keymaps = {
					init_selection = "<Enter>",
					node_incremental = "<Enter>",
					scope_incremental = false,
					node_decremental = "<BS>",
				},
			},
		})
	end,
}
