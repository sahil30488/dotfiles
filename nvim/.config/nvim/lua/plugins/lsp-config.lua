-- LSP setup using Neovim's native API (0.11+):
--   vim.lsp.config(name, cfg)  -> merges cfg on top of nvim-lspconfig's lsp/<name>.lua defaults
--   vim.lsp.enable(name)       -> starts the server on matching filetypes
-- nvim-lspconfig now only ships the lsp/<name>.lua config files; its old
-- `require("lspconfig")[name].setup()` framework is deprecated.
-- mason-lspconfig v2 calls vim.lsp.enable() for every *installed* server (automatic_enable).
return {
	"neovim/nvim-lspconfig",
	event = { "BufReadPre", "BufNewFile" },
	dependencies = {
		"saghen/blink.cmp",
		"williamboman/mason.nvim",
		"williamboman/mason-lspconfig.nvim",
		{ "antosha417/nvim-lsp-file-operations", config = true },
	},
	config = function()
		local keymap = vim.keymap

		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
			callback = function(ev)
				local opts = { buffer = ev.buf, silent = true }
				local function map(mode, lhs, rhs, desc)
					keymap.set(mode, lhs, rhs, vim.tbl_extend("force", opts, { desc = desc }))
				end

				map("n", "gR", "<cmd>Telescope lsp_references<CR>", "Show LSP references")
				map("n", "gd", vim.lsp.buf.declaration, "Go to declaration")
				map("n", "gD", "<cmd>Telescope lsp_definitions<CR>", "Show LSP definitions")
				map("n", "gi", "<cmd>Telescope lsp_implementations<CR>", "Show LSP implementations")
				map("n", "gt", "<cmd>Telescope lsp_type_definitions<CR>", "Show LSP type definitions")
				map({ "n", "v" }, "<leader>a", vim.lsp.buf.code_action, "See available code actions")
				map("n", "R", vim.lsp.buf.rename, "Smart rename")
				map("n", "<leader>d", "<cmd>Telescope diagnostics bufnr=0<CR>", "Show buffer diagnostics")
				map("n", "<leader>D", vim.diagnostic.open_float, "Show line diagnostics")
				map("n", "K", vim.lsp.buf.hover, "Show documentation for what is under cursor")
				map("n", "<leader>rs", "<cmd>LspRestart<CR>", "Restart LSP")

				-- Per-server tweaks. Done here rather than via `on_attach` in vim.lsp.config,
				-- because that would replace nvim-lspconfig's own on_attach (e.g. clangd's
				-- :LspClangdSwitchSourceHeader command).
				local client = vim.lsp.get_client_by_id(ev.data.client_id)
				if not client then
					return
				end
				if client.name == "clangd" then
					client.server_capabilities.signatureHelpProvider = nil
				elseif client.name == "ruff" then
					-- pyright provides hover; ruff's hover only documents lint rules
					client.server_capabilities.hoverProvider = false
				end
			end,
		})

		vim.diagnostic.config({
			signs = {
				text = {
					[vim.diagnostic.severity.ERROR] = " ",
					[vim.diagnostic.severity.WARN] = " ",
					[vim.diagnostic.severity.HINT] = "󰠠 ",
					[vim.diagnostic.severity.INFO] = " ",
				},
			},
		})

		-- Shared defaults for every server: advertise blink.cmp's completion capabilities
		-- (snippets, resolve, etc.) so servers send richer completion items.
		-- positionEncodings: offer only UTF-16 so every server uses the same column units;
		-- otherwise ruff picks UTF-8 while pyright uses UTF-16 on the same buffer.
		vim.lsp.config("*", {
			capabilities = require("blink.cmp").get_lsp_capabilities({
				general = { positionEncodings = { "utf-16" } },
			}),
		})

		vim.lsp.config("graphql", {
			filetypes = { "graphql", "svelte", "typescriptreact", "javascriptreact" },
		})

		vim.lsp.config("emmet_ls", {
			filetypes = { "html", "typescriptreact", "javascriptreact", "css", "sass", "scss", "less", "svelte" },
		})

		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					completion = { callSnippet = "Replace" },
				},
			},
		})

		-- Must run after the vim.lsp.config() calls above (it calls vim.lsp.enable()).
		require("mason-lspconfig").setup({
			ensure_installed = {
				"ts_ls",
				"html",
				"cssls",
				"tailwindcss",
				"svelte",
				"lua_ls",
				"graphql",
				"emmet_ls",
				"prismals",
				"pyright",
				"ruff",
				"clangd",
			},
			automatic_enable = {
				-- stylua is installed as a formatter (used by conform), not as a language server
				exclude = { "stylua" },
			},
		})
	end,
}
