local dap = require("dap")

dap.adapters.python = {
    type = "executable",
    command = vim.fn.stdpath("data") .. "/mason/bin/debugpy-adapter",
}

-- The active environment, else the project's .venv (uv), else system Python
local function python()
    local env = os.getenv("VIRTUAL_ENV") or os.getenv("CONDA_PREFIX")
    for _, dir in ipairs({ env or "", vim.fn.getcwd() .. "/.venv" }) do
        if vim.fn.executable(dir .. "/bin/python") == 1 then return dir .. "/bin/python" end
    end
    return "python"
end

dap.configurations.python = {
    {
        name = "Launch Python Script",
        type = "python",
        request = "launch",
        program = "${file}",
        cwd = "${workspaceFolder}",
        pythonPath = python,
    },
    {
        name = "Launch with Arguments",
        type = "python",
        request = "launch",
        program = "${file}",
        args = function()
            return vim.split(vim.fn.input("Arguments: "), " ", { trimempty = true })
        end,
        pythonPath = python,
        console = "integratedTerminal",
        justMyCode = false, -- also step into library code
    },
}
