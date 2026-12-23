return {
    settings = {
        python = {
            analysis = {
                typeCheckingMode = "basic",
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = "workspace",
            },
        },
    },
    -- Use the project's .venv (uv) so installed packages are found
    before_init = function(_, config)
        local python = (config.root_dir or vim.fn.getcwd()) .. "/.venv/bin/python"
        if vim.fn.executable(python) == 1 then
            config.settings.python.pythonPath = python
        end
    end,
}
