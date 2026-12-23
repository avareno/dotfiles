-- Debugger. Debug adapters and launch options live in lua/debugger/.
return {
    {
        "mfussenegger/nvim-dap",
        dependencies = {
            { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
            {
                "jay-babu/mason-nvim-dap.nvim",
                dependencies = { "williamboman/mason.nvim" },
                opts = { ensure_installed = { "python", "codelldb" } },
            },
        },
        config = function()
            local dap = require("dap")
            local dapui = require("dapui")

            dapui.setup({
                layouts = {
                    {
                        elements = {
                            { id = "scopes", size = 0.40 },
                            { id = "breakpoints", size = 0.20 },
                            { id = "stacks", size = 0.20 },
                            { id = "watches", size = 0.20 },
                        },
                        size = 40,
                        position = "left",
                    },
                    {
                        elements = {
                            { id = "repl", size = 0.50 },
                            { id = "console", size = 0.50 },
                        },
                        size = 10,
                        position = "bottom",
                    },
                },
            })
            dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
            dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
            dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end

            local map = vim.keymap.set
            map("n", "<F5>", dap.continue, { desc = "Start/Continue Debugging" })
            map("n", "<F10>", dap.step_over, { desc = "Step Over" })
            map("n", "<F11>", dap.step_into, { desc = "Step Into" })
            map("n", "<F12>", dap.step_out, { desc = "Step Out" })
            map("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle Breakpoint" })
            map("n", "<leader>dB", function()
                dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
            end, { desc = "Set Conditional Breakpoint" })
            map("n", "<leader>dr", dap.repl.open, { desc = "Open REPL" })
            map("n", "<leader>dl", dap.run_last, { desc = "Run Last Debugging Session" })
            map("n", "<leader>dq", dap.terminate, { desc = "Terminate Debugging" })

            require("debugger.native")
            require("debugger.python")
        end,
    },
}
