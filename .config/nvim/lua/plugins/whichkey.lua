-- Keybinds guide
return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
        spec = {
            { "<leader>c", group = "Code" },
            { "<leader>d", group = "Debugger" },
            { "<leader>f", group = "Flutter" },
            { "<leader>g", group = "Git / Go to" },
            { "<leader>q", group = "Session" },
            { "<leader>r", group = "Rename" },
            { "<leader>x", group = "Trouble" },
        },
    },
}
