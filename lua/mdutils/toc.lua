local util = require("mdutils.util")

local M = {}

-- Insert a list of links to the headers below the cursor.
function M.run()
    local headers = util.headers(vim.api.nvim_buf_get_lines(0, 0, -1, false))
    if #headers == 0 then
        util.notify("no markdown headers found")
        return
    end

    local min = math.huge
    for _, h in ipairs(headers) do min = math.min(min, h.level) end

    local lines = {}
    for i, slug in ipairs(util.header_slugs(headers)) do
        local h = headers[i]
        local label = h.text:gsub("[%[%]]", "\\%0")
        lines[i] = ("%s- [%s](#%s)"):format(string.rep("  ", h.level - min), label, slug)
    end

    local lnum = vim.api.nvim_win_get_cursor(0)[1]
    vim.api.nvim_buf_set_lines(0, lnum, lnum, false, lines)
end

return M
