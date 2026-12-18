-- Completion engine (replaces nvim-cmp + LuaSnip + lspkind).
-- Uses Neovim's built-in vim.snippet for expansion and loads friendly-snippets natively.
return {
	"saghen/blink.cmp",
	version = "1.*", -- release tags ship a prebuilt Rust fuzzy matcher
	event = { "InsertEnter", "CmdlineEnter" },
	dependencies = { "rafamadriz/friendly-snippets" },
	---@module "blink.cmp"
	---@type blink.cmp.Config
	opts = {
		keymap = {
			-- Same keys as the old nvim-cmp setup. <Tab> is deliberately left alone for Copilot.
			preset = "none",
			["<C-k>"] = { "select_prev", "fallback" },
			["<C-j>"] = { "select_next", "fallback" },
			["<C-b>"] = { "scroll_documentation_up", "fallback" },
			["<C-f>"] = { "scroll_documentation_down", "fallback" },
			["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
			["<C-e>"] = { "hide", "fallback" },
			-- Only accepts an item you explicitly selected; otherwise inserts a newline
			["<CR>"] = { "accept", "fallback" },
			-- Jump between snippet placeholders
			["<C-l>"] = { "snippet_forward", "fallback" },
			["<C-h>"] = { "snippet_backward", "fallback" },
		},
		completion = {
			-- Equivalent of completeopt=noselect: nothing selected or inserted until you pick it
			list = { selection = { preselect = false, auto_insert = false } },
			documentation = { auto_show = true, auto_show_delay_ms = 300 },
		},
		signature = { enabled = true },
		sources = {
			default = { "lazydev", "lsp", "path", "snippets", "buffer" },
			providers = {
				lazydev = {
					name = "LazyDev",
					module = "lazydev.integrations.blink",
					score_offset = 100, -- rank lazydev's require()/module completions first in Lua
				},
			},
		},
		fuzzy = { implementation = "prefer_rust_with_warning" },
	},
	opts_extend = { "sources.default" },
}
