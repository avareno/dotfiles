-- Highlighting and indentation from real parsers
return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    config = function()
        local ts = require("nvim-treesitter")
        ts.install({
            "c", "cpp", "cuda", "cmake", "make",
            "python", "lua", "rust", "go", "java", "dart", "php",
            "html", "css", "javascript", "typescript", "tsx",
            "json", "yaml", "toml", "bash", "sql",
            "markdown", "markdown_inline",
        })

        local function start(buf, lang)
            if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then
                return
            end
            if vim.treesitter.query.get(lang, "indents") then
                vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
        end

        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
            callback = function(args)
                local lang = vim.treesitter.language.get_lang(args.match)
                if not lang then return end
                if vim.treesitter.language.add(lang) then
                    start(args.buf, lang)
                elseif vim.tbl_contains(ts.get_available(), lang) then
                    -- Missing parser: install it, then switch it on
                    ts.install(lang):await(vim.schedule_wrap(function() start(args.buf, lang) end))
                end
            end,
        })
    end,
}
