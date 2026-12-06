local util = require("mdutils.util")
local openAt = require("mdutils.openAt")

local M = {}

-- URL under the cursor: markdown link first, then a bare URL.
-- Returns url, text after the link (for a trailing timestamp).
local function current_url()
    local entry, line = util.current_link()
    if entry then return entry.link, line:sub(entry.stop + 1) end
    local url = vim.ui._get_urls and vim.ui._get_urls()[1] or vim.fn.expand("<cfile>")
    return url, ""
end

-- Stream the video URL under the cursor in the media player (mpv needs yt-dlp):
--   [x](https://youtu.be/...)           → from the start, or the URL's ?t=
--   [x](https://youtu.be/...) 00:01:23  → at the trailing timestamp
function M.run()
    local url, after = current_url()
    if not url or not url:match("^https?://") then
        util.notify("no URL under cursor", vim.log.levels.WARN)
        return
    end
    local ts = openAt.parse_trailing_arg(after)
    openAt.open_media(url, ts or openAt.url_timestamp(url))
end

return M
