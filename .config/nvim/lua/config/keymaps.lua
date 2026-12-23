-- General keymaps. Plugin keymaps live next to the plugin in lua/plugins/.
local map = vim.keymap.set

-- Diagnostics
map("n", "<leader>e", vim.diagnostic.setqflist, { desc = "List errors" })

-- Indent and keep the selection
map("v", "<Tab>", ">gv", { desc = "Indent" })
map("v", "<S-Tab>", "<gv", { desc = "Unindent" })
