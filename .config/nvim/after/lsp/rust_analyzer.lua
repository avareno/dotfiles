return {
    settings = {
        ["rust-analyzer"] = {
            cargo = { allFeatures = true },
            check = { command = "clippy" },
            diagnostics = { disabled = { "unresolved-proc-macro" } },
            procMacro = { enable = true },
        },
    },
}
