-- Configures lua_ls for editing Neovim config/plugins: `vim` globals, plugin types,
-- and require() completion. Replaces the end-of-life neodev.nvim.
return {
	"folke/lazydev.nvim",
	ft = "lua",
	opts = {
		library = {
			-- Load luvit types when the `vim.uv` word is found
			{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
		},
	},
}
