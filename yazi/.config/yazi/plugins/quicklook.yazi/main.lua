--- @since 26.9.1
-- Preview Office / iWork documents (docx, pptx, xlsx, pages, key, numbers, ...)
-- by asking macOS Quick Look to render the first page as a PNG.
-- Modelled on yazi's built-in pdf previewer: preload() renders into yazi's
-- preview cache once, peek() just displays the cached image.

local M = {}

-- $1 = cache path (no extension), $2 = source file.
-- qlmanage writes "<outdir>/<basename>.png", so render into a private temp dir
-- and move the single PNG to "$1.png". `timeout` guards against Quick Look
-- hanging forever on corrupt files (observed with a 0-byte .docx).
local RENDER = [[
[ -s "$2" ] || { echo "empty file" >&2; exit 2; }
d=$(mktemp -d) || exit 1
trap 'rm -rf "$d"' EXIT
timeout 8 qlmanage -t -s 1600 -o "$d" "$2" >/dev/null 2>&1
for f in "$d"/*.png; do [ -f "$f" ] && mv "$f" "$1.png" && exit 0; done
echo "Quick Look could not render this file" >&2
exit 1
]]

function M:peek(job)
	local start, cache = os.clock(), ya.file_cache(job)
	if not cache then
		return
	end

	local ok, err = self:preload(job)
	if not ok or err then
		return ya.preview_widget(job, err)
	end

	ya.sleep(math.max(0, rt.preview.image_delay / 1000 + start - os.clock()))

	local _, err = ya.image_show(cache, job.area)
	ya.preview_widget(job, err)
end

-- Quick Look only renders the first page, so there is nothing to scroll.
function M:seek() end

function M:preload(job)
	local cache = ya.file_cache(job)
	if not cache or fs.cha(cache) then
		return true
	end

	local output, err = Command("sh")
		:arg({ "-c", RENDER, "sh", tostring(cache), tostring(job.file.path) })
		:output()

	if not output then
		return true, Err("Failed to start `qlmanage`, error: %s", err)
	elseif not output.status.success then
		return true, Err("No preview: %s", output.stderr)
	end

	return ya.image_precache(Url(cache .. ".png"), cache)
end

return M
