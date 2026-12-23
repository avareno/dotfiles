return {
    "akinsho/bufferline.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
        require("bufferline").setup({
            options = {
                hover = {
                    enabled = true,
                    delay = 0,
                    reveal = { "close" },
                },
            },
        })
        vim.keymap.set("n", "<Tab>", "<cmd>BufferLineCycleNext<cr>", { desc = "Next buffer" })
        vim.keymap.set("n", "<S-Tab>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Previous buffer" })
        vim.keymap.set({ "n", "v" }, "<leader>w", "<cmd>bd<cr>", { desc = "Close Buffer" })
    end,
}
