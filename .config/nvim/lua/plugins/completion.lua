-- Autocompletion and snippets
return {
    {
        "L3MON4D3/LuaSnip",
        dependencies = { "rafamadriz/friendly-snippets" },
        config = function()
            local ls = require("luasnip")
            require("luasnip.loaders.from_vscode").lazy_load()

            vim.keymap.set({ "i", "s" }, "<C-k>", function()
                if ls.expand_or_jumpable() then ls.expand_or_jump() end
            end, { desc = "Snippet: expand or next field" })
            vim.keymap.set({ "i", "s" }, "<C-j>", function()
                if ls.jumpable(1) then ls.jump(1) end
            end, { desc = "Snippet: next field" })
            vim.keymap.set({ "i", "s" }, "<C-l>", function()
                if ls.jumpable(-1) then ls.jump(-1) end
            end, { desc = "Snippet: previous field" })

            ls.add_snippets("html", {
                ls.parser.parse_snippet(
                    "html",
                    [[
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${1:Document}</title>
</head>
<body>
    ${0}
</body>
</html>
]]
                ),
            })
            ls.add_snippets("php", {
                ls.parser.parse_snippet(
                    "php",
                    [[
<?php
/**
 * ${1:Description}
 */
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${2:Title}</title>
</head>
<body>
    ${0}
</body>
</html>
]]
                ),
            })
            -- CUDA files also get the C++ snippets
            ls.filetype_extend("cuda", { "cpp" })
        end,
    },
    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "saadparwaiz1/cmp_luasnip",
            "L3MON4D3/LuaSnip",
        },
        config = function()
            local cmp = require("cmp")
            cmp.setup({
                snippet = {
                    expand = function(args)
                        require("luasnip").lsp_expand(args.body)
                    end,
                },
                window = {
                    completion = cmp.config.window.bordered(),
                    documentation = cmp.config.window.bordered(),
                },
                mapping = cmp.mapping.preset.insert({
                    ["<C-b>"] = cmp.mapping.scroll_docs(-4),
                    ["<C-f>"] = cmp.mapping.scroll_docs(4),
                    ["<C-Space>"] = cmp.mapping.complete(),
                    ["<C-e>"] = cmp.mapping.abort(),
                    ["<CR>"] = cmp.mapping.confirm({ select = true }),
                    ["<Tab>"] = cmp.mapping.select_next_item(),
                    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
                }),
                sources = cmp.config.sources({
                    { name = "lazydev" },
                    { name = "nvim_lsp" },
                    { name = "luasnip" },
                    { name = "path" },
                }, {
                    { name = "buffer", keyword_length = 3 },
                }),
            })
        end,
    },
}
