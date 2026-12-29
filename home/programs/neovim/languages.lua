-- LSP
vim.api.nvim_create_autocmd("LspAttach", {
    desc = "Enable built-in LSP completion and snippet expansion",
    group = vim.api.nvim_create_augroup("lsp-completion", { clear = true }),
    callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client:supports_method("textDocument/completion", event.buf) then
            vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
        end
    end,
})

vim.lsp.enable("ts_ls")
vim.lsp.enable("oxfmt")
vim.lsp.enable("oxlint")
vim.lsp.enable("lua_ls")
vim.lsp.enable("pyright")
vim.lsp.enable("gopls")
vim.lsp.enable("rust_analyzer")
vim.lsp.enable("bashls")
vim.lsp.enable("astro")
vim.lsp.enable("html")
vim.lsp.enable("tailwindcss")
vim.lsp.enable("cssls")
vim.lsp.enable("marksman")
vim.lsp.enable("taplo")
vim.lsp.enable("yamlls")
vim.lsp.enable("nixd")

-- Formatter
require("conform").setup({
    formatters_by_ft = {
        lua = { "stylua" },
        javascript = { "oxfmt" },
        typescript = { "oxfmt" },
        javascriptreact = { "oxfmt" },
        typescriptreact = { "oxfmt" },
        json = { "oxfmt" },
        jsonc = { "oxfmt" },
        yaml = { "oxfmt" },
        toml = { "oxfmt" },
        html = { "oxfmt" },
        css = { "oxfmt" },
        scss = { "oxfmt" },
        markdown = { "oxfmt" },
        nix = { "nixfmt" },
    },
    format_on_save = {
        -- These options will be passed to conform.format()
        timeout_ms = 500,
        lsp_format = "fallback",
    },
})
