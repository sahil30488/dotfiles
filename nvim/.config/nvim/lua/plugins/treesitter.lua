-- nvim-treesitter `main` branch: a rewrite where the plugin only installs parsers and
-- queries. Highlighting, folding and node selection are built into Neovim itself, so
-- they're switched on per buffer below. Needs `tree-sitter-cli` (installed via Mason).
-- Does not support lazy-loading.
local parsers = {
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
}

return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		require("nvim-treesitter").install(parsers) -- async; no-op when already installed

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
			callback = function(ev)
				-- pcall: start() errors when no parser exists for this filetype
				if not pcall(vim.treesitter.start, ev.buf) then
					return
				end
				vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

				-- Incremental selection via Neovim's built-in `an` (parent node) / `in` (child node).
				-- Buffer-local, so <CR> keeps working in quickfix/help/etc. buffers.
				local map = function(mode, lhs, rhs, desc)
					vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, remap = true, desc = desc })
				end
				map("n", "<CR>", "van", "Start node selection")
				map("x", "<CR>", "an", "Expand selection to parent node")
				map("x", "<BS>", "in", "Shrink selection to child node")
			end,
		})
	end,
}
