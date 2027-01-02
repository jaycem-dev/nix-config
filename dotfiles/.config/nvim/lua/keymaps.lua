local map = vim.keymap.set

-- builtin plugins
vim.cmd("packadd nvim.undotree")
vim.keymap.set("n", "<leader>u", require("undotree").open, { desc = "Toggle undotree" })

map("t", "<esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlights" })

-- file explorer
map("n", "-", "<Plug>(nvim-dir-up)", { desc = "Open parent directory" })

-- Leave Tab to native snippet navigation.
vim.g.copilot_no_tab_map = true
map("i", "<C-j>", [[copilot#Accept("\<CR>")]], {
    desc = "Accept Copilot suggestion",
    expr = true,
    replace_keycodes = false,
    silent = true,
})

-- buffers
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete current buffer" })
map("n", "<leader>bl", "<cmd>buffer #<cr>", { desc = "Last buffer" })

-- clipboard and registers
map("v", "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map("n", "<leader>y", '"+y', { desc = "Yank to system clipboard" })

-- tab management
map("n", "<leader>tt", "<cmd>tabnew<cr>", { desc = "New tab" })
map("n", "<leader>tq", "<cmd>tabclose<cr>", { desc = "Close tab" })
map("n", "<leader>tn", "<cmd>tabnext<cr>", { desc = "Next tab" })
map("n", "<leader>tp", "<cmd>tabprevious<cr>", { desc = "Previous tab" })

map("n", "<leader>q", function()
    local is_open = vim.iter(vim.fn.getwininfo()):any(function(win)
        return win.quickfix == 1
    end)
    vim.cmd(is_open and "cclose" or "copen")
end, { desc = "Toggle Quickfix List" })

-- copy current file path
map("n", "<leader>c", function()
    local path = vim.fn.expand("%:.")
    vim.fn.setreg("+", path)
    vim.notify("Copied: " .. path)
end, { desc = "Copy file path" })
