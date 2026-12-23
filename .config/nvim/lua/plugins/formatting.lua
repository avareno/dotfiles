-- Formatters, run with Alt+Shift+F
return {
    {
        "stevearc/conform.nvim",
        config = function()
            local web = { "prettierd" }
            local clang = { "clang-format" }
            require("conform").setup({
                formatters_by_ft = {
                    lua = { "stylua" },
                    python = { "ruff_organize_imports", "ruff_format" },
                    c = clang,
                    cpp = clang,
                    cuda = clang,
                    sql = { "sql_formatter" },
                    javascript = web,
                    javascriptreact = web,
                    typescript = web,
                    typescriptreact = web,
                    css = web,
                    html = web,
                    json = web,
                    yaml = web,
                    markdown = web,
                },
                -- Everything else uses its language server
                default_format_opts = { lsp_format = "fallback", timeout_ms = 3000 },
                formatters = {
                    stylua = { prepend_args = { "--indent-type", "Spaces", "--indent-width", "4" } },
                    sql_formatter = { prepend_args = { "-c", '{"tabWidth": 4}' } },
                    ["clang-format"] = {
                        -- A project's own .clang-format wins
                        prepend_args = function(_, ctx)
                            if vim.fs.root(ctx.dirname, { ".clang-format", "_clang-format" }) then
                                return {}
                            end
                            return { "--style={BasedOnStyle: LLVM, IndentWidth: 4}" }
                        end,
                    },
                },
            })
            vim.keymap.set({ "n", "i", "v" }, "<A-S-f>", function()
                require("conform").format()
            end, { desc = "Format" })
        end,
    },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        dependencies = { "williamboman/mason.nvim" },
        opts = {
            ensure_installed = { "stylua", "prettierd", "sql-formatter", "clang-format", "ruff" },
        },
    },
}
