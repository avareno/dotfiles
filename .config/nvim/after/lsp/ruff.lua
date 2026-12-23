-- pyright already shows documentation on hover
return {
    on_attach = function(client) client.server_capabilities.hoverProvider = false end,
}
