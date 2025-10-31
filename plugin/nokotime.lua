vim.api.nvim_create_user_command("Nokotime", function(opts)
	local nokotime = require("nokotime")
	nokotime.command(opts)
end, {
	nargs = "+",
	complete = function(arg_lead, cmdline, _)
		local nokotime = require("nokotime")
		nokotime.complete(arg_lead, cmdline)
	end,
})
