--Databse client interface for nvim
return {
	"kndndrj/nvim-dbee",
	dependencies = {
		"MunifTanjim/nui.nvim",
	},
	build = function()
		-- Install tries to automatically detect the install method.
		-- if it fails, try calling it with one of these parameters:
		--    "curl", "wget", "bitsadmin", "go"
		require("dbee").install()
	end,
	config = function()
		-- Neovim 0.13 removed BufModifiedSet, which dbee still uses.
		-- Remove this once dbee supports "OptionSet modified".
		if vim.fn.exists("##BufModifiedSet") == 0 then
			local utils = require("dbee.utils")
			local create = utils.create_singleton_autocmd
			utils.create_singleton_autocmd = function(events, opts)
				if not vim.tbl_contains(events, "BufModifiedSet") then
					return create(events, opts)
				end
				if utils.once("modified_autocmd_" .. opts.buffer) then
					vim.api.nvim_create_autocmd("OptionSet", {
						pattern = "modified",
						callback = function()
							-- args.buf is always 0 here, the changed buffer is the current one
							if vim.api.nvim_get_current_buf() == opts.buffer then
								vim.schedule(opts.callback)
							end
						end,
					})
				end
			end
		end

		require("dbee").setup( --[[optional config]])
	end,
}
