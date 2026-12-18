return {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		on_attach = function(bufnr)
			local gs = require("gitsigns")
			local function map(mode, lhs, rhs, desc)
				vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
			end
			-- `gp` belongs to goto-preview; hunk actions live under <leader>H* (<leader>h is oldfiles) and ]h/[h
			map("n", "]h", function()
				gs.nav_hunk("next")
			end, "Next git hunk")
			map("n", "[h", function()
				gs.nav_hunk("prev")
			end, "Previous git hunk")
			map("n", "<leader>Hp", gs.preview_hunk, "Preview git hunk")
			map("n", "<leader>Hs", gs.stage_hunk, "Stage git hunk")
			map("n", "<leader>Hr", gs.reset_hunk, "Reset git hunk")
			map("n", "<leader>Hb", gs.blame_line, "Blame line")
		end,
	},
}
