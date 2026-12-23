-- C, C++, CUDA (CPU side only, use cuda-gdb for kernels) and Rust
local dap = require("dap")

dap.adapters.codelldb = {
    type = "server",
    port = "${port}",
    executable = {
        command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
        args = { "--port", "${port}" },
    },
}

-- Uses the likely path if it exists, else asks for the program
local function launch(name, guess)
    return {
        name = name,
        type = "codelldb",
        request = "launch",
        program = function()
            local path = guess()
            if vim.fn.executable(path) == 1 then return path end
            return vim.fn.input("Path to executable: ", path, "file")
        end,
        cwd = "${workspaceFolder}",
        stopOnEntry = false,
    }
end

dap.configurations.rust = {
    launch("Launch Rust Program", function()
        local cwd = vim.fn.getcwd()
        return cwd .. "/target/debug/" .. vim.fn.fnamemodify(cwd, ":t")
    end),
}

dap.configurations.cpp = {
    -- build/<file name>, the usual place with CMake
    launch("Launch C/C++/CUDA program", function()
        return vim.fn.getcwd() .. "/build/" .. vim.fn.expand("%:t:r")
    end),
}
dap.configurations.c = dap.configurations.cpp
dap.configurations.cuda = dap.configurations.cpp
