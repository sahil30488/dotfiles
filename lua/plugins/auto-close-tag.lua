-- Auto close/rename HTML/JSX tags (uses treesitter)
return {
	"windwp/nvim-ts-autotag",
	event = { "BufReadPre", "BufNewFile" },
	opts = {},
}
