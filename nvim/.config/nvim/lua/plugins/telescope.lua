-- One telescope.setup() call for core + all extensions. (Previously each extension
-- spec called setup() again, so the final config depended on plugin load order.)
local rg_excludes = {
	"--glob=!**/node_modules/*",
	"--glob=!**/.venv/*",
	"--glob=!**/venv/*",
	"--glob=!**/ve/*",
	"--glob=!**/.ve/*",
	"--glob=!**/.git/*",
	"--glob=!**/__pycache__/*",
}

return {
	"nvim-telescope/telescope.nvim",
	version = "*", -- latest release tag; 0.1.x is frozen (2024) and calls LSP APIs removed in Neovim 0.12+
	dependencies = {
		"nvim-lua/plenary.nvim",
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		"nvim-tree/nvim-web-devicons",
		"nvim-telescope/telescope-ui-select.nvim",
		"nvim-telescope/telescope-file-browser.nvim",
		{ "AckslD/nvim-neoclip.lua", config = true },
	},
	config = function()
		local telescope = require("telescope")
		local actions = require("telescope.actions")
		local fb_actions = require("telescope._extensions.file_browser.actions")

		telescope.setup({
			defaults = {
				path_display = { "smart" },
				vimgrep_arguments = vim.list_extend({
					"rg",
					"--color=never",
					"--no-heading",
					"--with-filename",
					"--line-number",
					"--column",
					"--smart-case",
					"--hidden", -- search hidden files
				}, rg_excludes),
				mappings = {
					i = {
						["<C-k>"] = actions.move_selection_previous,
						["<C-j>"] = actions.move_selection_next,
						["<C-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
					},
				},
			},
			pickers = {
				find_files = {
					find_command = vim.list_extend({ "rg", "--files", "--hidden" }, rg_excludes),
				},
			},
			extensions = {
				["ui-select"] = { require("telescope.themes").get_dropdown({}) },
				file_browser = {
					hijack_netrw = true, -- use telescope-file-browser instead of netrw
					hidden = true,
					mappings = {
						["n"] = {
							["a"] = fb_actions.create,
							["r"] = fb_actions.rename,
							["m"] = fb_actions.move,
							["y"] = fb_actions.copy,
							["d"] = fb_actions.remove,
							["o"] = fb_actions.open,
							["p"] = fb_actions.goto_parent_dir,
							["`"] = fb_actions.goto_home_dir,
							["c"] = fb_actions.goto_cwd,
							["cd"] = fb_actions.change_cwd,
							["f"] = fb_actions.toggle_browser,
							["h"] = fb_actions.toggle_hidden,
							["s"] = fb_actions.toggle_all,
							["<bs>"] = fb_actions.backspace,
							["/"] = function()
								vim.cmd("startinsert")
							end,
							["<PageUp>"] = actions.preview_scrolling_up,
							["<PageDown>"] = actions.preview_scrolling_down,
						},
					},
				},
			},
		})

		telescope.load_extension("fzf")
		telescope.load_extension("ui-select")
		telescope.load_extension("file_browser")
		telescope.load_extension("neoclip")

		local keymap = vim.keymap
		keymap.set("n", "<leader>f", "<cmd>Telescope find_files<cr>", { desc = "Fuzzy find files in cwd" })
		keymap.set("n", "<leader>g", "<cmd>Telescope live_grep<cr>", { desc = "Find string in cwd" })
		keymap.set("n", "<leader>c", "<cmd>Telescope grep_string<cr>", { desc = "Find string under cursor in cwd" })
		keymap.set("n", "<leader>h", "<cmd>Telescope oldfiles<cr>", { desc = "Search old files" })
		keymap.set("n", "<leader>r", "<cmd>Telescope registers<cr>", { desc = "Find registers" })
		keymap.set("n", "<leader>i", "<cmd>Telescope git_status<cr>", { desc = "Git status" })
		keymap.set("n", "<leader>p", "<cmd>Telescope neoclip<cr>", { desc = "Clipboard history" })
		keymap.set("n", "<leader>o", "<cmd>Telescope file_browser<cr>", { desc = "File browser" })
	end,
}
