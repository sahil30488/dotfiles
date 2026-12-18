-- Define a function to highlight the yanked area
local function highlight_yank()
	vim.highlight.on_yank({ higroup = "IncSearch", timeout = 200 })
end

-- Create an autocommand group
local yank_group = vim.api.nvim_create_augroup("YankHighlight", { clear = true })

-- Add the autocommand to the group
vim.api.nvim_create_autocmd("TextYankPost", {
	callback = highlight_yank,
	group = yank_group,
	pattern = "*",
})

-- Transparent background: let the terminal (kitty background_opacity) show through.
-- Only the main editor surfaces are cleared; floats and popup menus stay opaque for readability.
local transparent_groups = {
	"Normal",
	"NormalNC",
	"SignColumn",
	"EndOfBuffer",
	"LineNr",
	"FoldColumn",
	"NeoTreeNormal",
	"NeoTreeNormalNC",
	"NeoTreeEndOfBuffer",
}

local function make_transparent()
	for _, group in ipairs(transparent_groups) do
		-- link = false resolves linked groups, so we keep their foreground/styles and only drop the background
		local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
		hl.bg = nil
		hl.ctermbg = nil
		vim.api.nvim_set_hl(0, group, hl)
	end
end

-- Re-apply whenever a colorscheme (re)loads, since that resets highlight groups
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("TransparentBackground", { clear = true }),
	callback = make_transparent,
})
make_transparent()
