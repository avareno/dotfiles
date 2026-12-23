return {
    "akinsho/toggleterm.nvim",
    version = "*",
    opts = {},
    keys = {
        { "t", "<cmd>ToggleTerm<cr>", desc = "Terminal" },
        { "<Esc>t", [[<C-\><C-n><cmd>ToggleTerm<cr>]], mode = "t", desc = "Close terminal" },
    },
}
