function _G.statusline_branch()
    local name = vim.fn.systemlist({ "git", "branch", "--show-current" })[1]
    return vim.v.shell_error == 0 and name ~= "" and ("  " .. name) or ""
end

function _G.statusline_file()
    local name = vim.fn.expand("%:~:.")
    return name
end

function _G.statusline_macro()
    local register = vim.fn.reg_recording()
    return register ~= "" and ("rec @" .. register .. " ") or ""
end

vim.o.statusline = table.concat({
    "%#MiniStatuslineModeNormal# %{toupper(mode())} %*",
    "%#gitcommitBranch#%{v:lua.statusline_branch()}%*",
    "%=",
    "%{v:lua.statusline_file()}",
    "%=",
    "%#Macro#%{v:lua.statusline_macro()}%*",
    "[%{&filetype}] %l:%c ",
})
