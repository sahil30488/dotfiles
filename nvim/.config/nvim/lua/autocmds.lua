-- Briefly highlight yanked text (vim.hl.hl_op replaces vim.highlight.on_yank in 0.13)
local op_group = vim.api.nvim_create_augroup("YankHighlight", { clear = true })
vim.api.nvim_create_autocmd("TextYankPost", {
	group = op_group,
	callback = function()
		vim.hl.hl_op({ higroup = "IncSearch", timeout = 200 })
	end,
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

-- Auto-save when leaving insert mode (Esc, or the jj mapping in keymaps.lua).
-- Only real, named, editable file buffers are written; terminals, prompts, neo-tree,
-- scratch and read-only buffers are skipped. :update writes only if the buffer changed.
-- nested = true lets this write fire BufWritePre/BufWritePost like a typed :w, so conform's
-- format_on_save, nvim-lint and other on-save hooks run. Without it, autocommands started
-- from inside an autocommand are skipped and the file is saved unformatted.
vim.api.nvim_create_autocmd("InsertLeave", {
	group = vim.api.nvim_create_augroup("AutoSaveOnInsertLeave", { clear = true }),
	nested = true,
	callback = function(args)
		local bo = vim.bo[args.buf]
		if bo.buftype ~= "" or not bo.modifiable or bo.readonly or not bo.modified then
			return
		end
		if vim.api.nvim_buf_get_name(args.buf) == "" then
			return
		end
		-- pcall so a failed write (e.g. permission denied) shows an error instead of a stack trace
		local ok, err = pcall(vim.cmd, "silent update")
		if not ok then
			vim.notify("Auto-save failed: " .. err, vim.log.levels.ERROR)
		end
	end,
})
