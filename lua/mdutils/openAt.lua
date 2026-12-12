local util = require("mdutils.util")

local M = {}

M.PDF_VIEWERS = {
    { "zathura",  "--page"        },
    { "papers",   "--page-index"  },
    { "evince",   "--page-index"  },
    { "atril",    "--page-index"  },
    { "xreader",  "--page-index"  },
    { "okular",   "--page"        },
    { "sioyek",   "--page",       app = "sioyek" },
}

M.MEDIA_PLAYERS = {
    { "mpv",  "--start",      false, app = "mpv" },  -- expects HH:MM:SS
    { "iina", "--mpv-start",  false },               -- expects HH:MM:SS
    { "vlc",  "--start-time", true,  app = "VLC" },  -- expects seconds
}

-- Parse the optional trailing arg after a link:
--   • timestamp    "HH:MM:SS" or "MM:SS"  → returned as string
--   • page number  num                    → returned as number
function M.parse_trailing_arg(after)
    local timestamp = after:match("^%s*(%d?%d:%d%d:%d%d)") or after:match("^%s*(%d?%d:%d%d)")
    local page = not timestamp and tonumber(after:match("^%s*(%d+)%s*$")) or nil
    return timestamp, page
end

local function find_software(list)
    for _, v in ipairs(list) do
        local exe = util.find_executable(v[1], v.app)
        if exe then
            return exe, v[2], v[3]
        end
    end
end

-- Timestamp in a video URL as "HH:MM:SS", or nil.
--   ?t=90 / ?t=90s / ?t=1h2m3s / #t=... / ?start=90
function M.url_timestamp(url)
    local t = url:match("[?&#]t=([%dhms]+)") or url:match("[?&]start=(%d+)")
    if not t then return nil end
    local secs = tonumber(t) or ((tonumber(t:match("(%d+)h")) or 0) * 3600
        + (tonumber(t:match("(%d+)m")) or 0) * 60 + (tonumber(t:match("(%d+)s")) or 0))
    if secs == 0 then return nil end
    return ("%02d:%02d:%02d"):format(math.floor(secs / 3600), math.floor(secs % 3600 / 60), secs % 60)
end

-- CONVERTER: "HH:MM:SS" (or "MM:SS") -> seconds
local function ts_to_seconds(ts)
    local h, m, s = ts:match("^(%d+):(%d+):(%d+)$")
    if not h then
        h = "0"
        m, s = ts:match("^(%d+):(%d+)$")
    end
    return tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(s)
end

-- Run cmd detached. Non-zero exit codes not listed in ok_codes call on_fail(code)
-- if given, else are reported as errors.
local function spawn(cmd, ok_codes, on_fail)
    vim.fn.jobstart(cmd, {
        detach = true,
        on_exit = function(_, code)
            if code == 0 or (ok_codes and ok_codes[code]) then return end
            if on_fail then
                on_fail(code)
            else
                util.notify(vim.fs.basename(cmd[1]) .. " exited with code " .. code, vim.log.levels.ERROR)
            end
        end,
    })
end

function M.open_pdf(resolved, page)
    local viewer, page_flag = find_software(M.PDF_VIEWERS)
    if not viewer then
        util.system_open(resolved)
        return
    end

    local cmd = { viewer }
    local msg = ("Opening PDF with %s → %s"):format(vim.fs.basename(viewer), resolved)
    if page and page_flag then
        vim.list_extend(cmd, { page_flag, tostring(page) })
        msg = msg .. (" (page %d)"):format(page)
    end
    table.insert(cmd, resolved)

    util.notify(msg)
    spawn(cmd)
end

-- on_fail(code) is called instead of reporting an error if the player fails.
function M.open_media(resolved, ts, on_fail)
    local player, ts_flag, wants_seconds = find_software(M.MEDIA_PLAYERS)
    if not player then
        util.system_open(resolved)
        return
    end

    local cmd = { player }
    local msg = ("Opening media with %s → %s"):format(vim.fs.basename(player), resolved)
    if ts and ts_flag then
        local value = wants_seconds and tostring(ts_to_seconds(ts)) or ts
        table.insert(cmd, ts_flag .. "=" .. value)
        msg = msg .. (" at %s"):format(ts)
    end
    if ts_flag then table.insert(cmd, "--") end
    table.insert(cmd, resolved)

    util.notify(msg)
    spawn(cmd, { [4] = true }, on_fail)  -- mpv exits 4 when quit via signal/window close
end

return M
