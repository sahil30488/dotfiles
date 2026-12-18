-- Peek definitions in a floating window
return {
	"rmagatti/goto-preview",
	dependencies = { "nvim-telescope/telescope.nvim" },
	keys = {
		{
			"gp",
			function()
				require("goto-preview").goto_preview_definition()
			end,
			desc = "Preview definition",
		},
		{
			"gq",
			function()
				require("goto-preview").close_all_win()
			end,
			desc = "Close all previews",
		},
	},
	config = function()
		require("goto-preview").setup({
			width = 120,
			height = 15,
			border = { "↖", "─", "┐", "│", "┘", "─", "└", "│" },
			default_mappings = false, -- its gpd/gpt/... maps would make `gp` wait for timeoutlen
			resizing_mappings = false,
			references = {
				telescope = require("telescope.themes").get_dropdown({ hide_preview = false }),
			},
			focus_on_open = true,
			dismiss_on_move = false,
			force_close = true,
			bufhidden = "wipe",
			stack_floating_preview_windows = true,
			preview_window_title = { enable = true, position = "left" },
		})
	end,
}
