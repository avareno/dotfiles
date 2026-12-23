-- Language servers. Settings per server live in after/lsp/<server>.lua.
return {
    { "nikvdp/ejs-syntax" },
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            -- Before any server is enabled
            vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })

            require("mason").setup()
            require("mason-lspconfig").setup({
                ensure_installed = { "lua_ls", "pyright", "ruff", "sqlls", "yamlls" },
                -- Starts every server installed with Mason. stylua is only used
                -- as a formatter, see formatting.lua.
                automatic_enable = { exclude = { "stylua" } },
            })
            -- C, C++ and CUDA: from the system clang package, not Mason
            vim.lsp.enable("clangd")

            local map = vim.keymap.set
            map("n", "<leader>df", vim.lsp.buf.hover, { desc = "Hover Documentation" })
            map("n", "<leader>gd", vim.lsp.buf.definition, { desc = "Go to Definition" })
            map("n", "<leader>gr", vim.lsp.buf.references, { desc = "Find References" })
            map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code Action" })
            map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename Symbol" })
            map("n", "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", { desc = "Switch C++ source/header" })
        end,
    },
}
