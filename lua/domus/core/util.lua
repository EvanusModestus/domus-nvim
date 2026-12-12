-- Utilities
-- Shared helper functions

local M = {}

-- Check if running in Termux (used by the LSP native-API fallback)
function M.is_termux()
    return vim.fn.getenv("TERMUX_VERSION") ~= vim.NIL
        or vim.fn.isdirectory("/data/data/com.termux") == 1
end

-- True on native Windows. WSL reports as linux, so this is only real win32.
function M.is_windows()
    return vim.fn.has("win32") == 1
end

-- Absolute path to a Mason-installed executable, with the right suffix per
-- platform: Mason writes .cmd launcher shims into mason/bin on Windows, bare
-- names elsewhere. Use for any hardcoded mason/bin/<tool> path.
function M.mason_bin(name)
    local ext = M.is_windows() and ".cmd" or ""
    return vim.fn.stdpath("data") .. "/mason/bin/" .. name .. ext
end

-- Minimum Go minor version (1.x) that can build the Mason Go tools from source.
-- gopls / goimports / gofumpt pin their build-time Go floor aggressively; `go install ...@latest`
-- on an older distro go dies with "requires go >= 1.NN", which Mason then retries every startup.
-- Bump this as the tools' floor moves (confirm with `go install golang.org/x/tools/gopls@latest`).
local GO_MIN_MINOR = 23

-- True only when a NATIVE go toolchain is usable for BUILDING Mason tools (gopls/goimports/gofumpt).
-- Two independent traps this guards against:
--   1. vim.fn.executable("go") is not enough: on WSL the Windows PATH leaks a go.exe under
--      /mnt/<drive>/..., which reports executable=1 but cannot build Linux Mason tools.
--   2. A present-but-too-old distro go (path check passes) fails the `go install ...@latest` build
--      on a version floor -- the "/usr/bin/go, yet gopls/goimports/gofumpt fail to install" loop.
-- So gate on the RESOLVED path AND the reported version, not mere presence. Returns false for: no go,
-- a Windows interop binary (/mnt/...), a .exe, an unparseable `go version`, or go older than the floor.
function M.has_go()
    local go = vim.fn.exepath("go")
    if go == "" then return false end
    if go:match("^/mnt/") or go:lower():match("%.exe$") then return false end

    -- `go version` -> "go version go1.27.4-X:nodwarf5 linux/amd64"; capture 1.<minor>.
    local out = vim.fn.system({ go, "version" })
    if vim.v.shell_error ~= 0 then return false end
    local major, minor = out:match("go(%d+)%.(%d+)")
    if not major then return false end
    major, minor = tonumber(major), tonumber(minor)
    if major < 1 or (major == 1 and minor < GO_MIN_MINOR) then return false end
    return true
end

return M
