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

-- True only when a NATIVE go toolchain is usable for building Mason tools (gopls/goimports/gofumpt).
-- vim.fn.executable("go") is NOT enough: on WSL the Windows PATH leaks a go.exe under /mnt/<drive>/...,
-- which reports executable=1 but cannot build Linux Mason tools -- so gate on the RESOLVED path, not
-- mere presence. Returns false for: no go, a Windows interop binary (/mnt/...), or a .exe.
function M.has_go()
    local go = vim.fn.exepath("go")
    if go == "" then return false end
    if go:match("^/mnt/") or go:lower():match("%.exe$") then return false end
    return true
end

return M
