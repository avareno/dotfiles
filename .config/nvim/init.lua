-- Layout:
--   lua/config/    options, keymaps, plugin manager
--   lua/plugins/   one file per plugin or topic, loaded automatically
--   after/lsp/     settings per language server
--   after/ftplugin/ settings per file type
require("config.options") -- first: sets the leader key
require("config.keymaps")
require("config.lazy")
