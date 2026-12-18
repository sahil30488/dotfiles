-- Mason installs external binaries (LSP servers, formatters, linters, CLIs).
-- LSP servers are declared in lsp-config.lua (mason-lspconfig); everything else here.
return {
	"williamboman/mason.nvim",
	lazy = false, -- puts Mason's bin dir on PATH at startup (conform, nvim-lint and treesitter need it)
	dependencies = {
		"WhoIsSethDaniel/mason-tool-installer.nvim",
	},
	config = function()
		require("mason").setup({
			ui = {
				icons = {
					package_installed = "✓",
					package_pending = "➜",
					package_uninstalled = "✗",
				},
			},
		})

		require("mason-tool-installer").setup({
			ensure_installed = {
				"prettier", -- js/ts/css/html/json/yaml/markdown formatter
				"stylua", -- lua formatter
				"eslint_d", -- js linter
				"mypy",
				"clang-format",
				"shellcheck",
				"shfmt",
				"tree-sitter-cli", -- needed by nvim-treesitter (main) to build parsers
			},
		})
	end,
}
